use crate::CommandExecutor;
use mizer_module::Injector;
use std::any::{type_name, Any};

type WrappedCallback =
    Box<dyn FnOnce(&mut CommandExecutor, &mut Injector) -> anyhow::Result<()> + Send + Sync>;

#[derive(Clone)]
pub(crate) struct InMainLoopExecutor {
    command_queue: flume::Sender<WrappedCallback>,
    query_queue: flume::Sender<WrappedCallback>,
}

impl InMainLoopExecutor {
    pub fn new() -> (Self, InMainLoopExecutionWorker) {
        let (command_sender, command_receiver) = flume::bounded(50);
        let (query_sender, query_receiver) = flume::bounded(50);

        (Self { command_queue: command_sender, query_queue: query_sender }, InMainLoopExecutionWorker { command_queue: command_receiver, query_queue: query_receiver })
    }

    pub fn run_in_main_loop<T: Any + Send>(
        &self,
        callback: impl FnOnce(&mut CommandExecutor, &mut Injector) -> T + Send + Sync + 'static,
        query: bool,
    ) -> anyhow::Result<T> {
        let (return_channel_sender, return_channel_receiver) =
            flume::bounded::<Box<dyn Any + Send>>(1);
        let callback_wrapper = move |executor: &mut _, injector: &mut _| {
            let result = callback(executor, injector);

            return_channel_sender
                .send(Box::new(result))
                .map_err(|_| anyhow::anyhow!("Executor dropped return channel"))
        };
        if query {
            self.query_queue.send(Box::new(callback_wrapper))?;
        }else {
            self.command_queue.send(Box::new(callback_wrapper))?;
        }

        let result = return_channel_receiver.recv()?;
        let result = result.downcast::<T>().map_err(|_| {
            anyhow::anyhow!(
                "Could not downcast result to expected type {}",
                type_name::<T>()
            )
        })?;

        Ok(*result)
    }
}

pub(crate) struct InMainLoopExecutionWorker {
    command_queue: flume::Receiver<WrappedCallback>,
    query_queue: flume::Receiver<WrappedCallback>,
}

impl InMainLoopExecutionWorker {
    pub fn process_commands(
        &mut self,
        executor: &mut CommandExecutor,
        injector: &mut Injector,
    ) -> anyhow::Result<()> {
        while let Ok(callback) = self.command_queue.try_recv() {
            callback(executor, injector)?;
        }

        Ok(())
    }

    pub fn process_queries(
        &mut self,
        executor: &mut CommandExecutor,
        injector: &mut Injector,
    ) -> anyhow::Result<()> {
        while let Ok(callback) = self.query_queue.try_recv() {
            callback(executor, injector)?;
        }

        Ok(())
    }
}
