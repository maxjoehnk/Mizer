use mizer_processing::*;

use crate::{CommandExecutor, InMainLoopExecutionWorker};

pub struct CommandProcessor {
    worker: InMainLoopExecutionWorker,
}

impl std::fmt::Debug for CommandProcessor {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("CommandProcessor").finish()
    }
}

impl CommandProcessor {
    pub(crate) fn new(worker: InMainLoopExecutionWorker) -> Self {
        Self { worker }
    }
}

impl Processor for CommandProcessor {
    fn priorities(&self) -> ProcessorPriorities {
        ProcessorPriorities {
            post_process: 100,
            ..Default::default()
        }
    }

    #[tracing::instrument]
    fn pre_process(&mut self, context: &mut dyn ProcessingContext) {
        let (executor, injector) = context.injector_mut().get_slice_mut::<CommandExecutor>().expect("Missing CommandExecutor in injector");
        if let Err(err) = self.worker.process_commands(executor, injector) {
            tracing::error!("Error processing commands {:?}", err);
        }
    }

    #[tracing::instrument]
    fn post_process(&mut self, context: &mut dyn ProcessingContext) {
        let (executor, injector) = context.injector_mut().get_slice_mut::<CommandExecutor>().expect("Missing CommandExecutor in injector");
        if let Err(err) = self.worker.process_queries(executor, injector) {
            tracing::error!("Error processing queries {:?}", err);
        }
    }
}
