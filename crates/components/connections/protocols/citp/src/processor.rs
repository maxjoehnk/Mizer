use mizer_processing::{ProcessingContext, Processor};

use crate::CitpConnectionManager;

pub struct UpdatedCitpConnectionProcessor;

impl Processor for UpdatedCitpConnectionProcessor {
    fn pre_process(&mut self, context: &mut dyn ProcessingContext) {
        let Some(manager) = context.injector_mut().get_mut::<CitpConnectionManager>() else {
            return;
        };
        manager.process_updates();
    }
}
