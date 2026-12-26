use mizer_processing::*;

use crate::DmxConnectionManager;

#[derive(Debug)]
pub(crate) struct DmxProcessor;

impl Processor for DmxProcessor {
    fn priorities(&self) -> ProcessorPriorities {
        ProcessorPriorities {
            post_process: 500,
            ..Default::default()
        }
    }

    fn pre_process(&mut self, context: &mut dyn ProcessingContext) {
        profiling::scope!("DmxProcessor::pre_process");
        if let Some(dmx) = context.injector_mut().get_mut::<DmxConnectionManager>() {
            dmx.buffer.pristine();
        }
    }

    #[tracing::instrument]
    fn post_process(&mut self, context: &mut dyn ProcessingContext) {
        profiling::scope!("DmxProcessor::post_process");
        if let Some(dmx) = context.injector_mut().get_mut::<DmxConnectionManager>() {
            dmx.flush();
            dmx.buffer.cleanup();
        }
    }
}
