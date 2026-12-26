use mizer_module::{ProcessingContext, Processor};

use crate::TimecodeManager;

pub struct TimecodeProcessor(TimecodeManager);

impl TimecodeProcessor {
    pub(crate) fn new(manager: TimecodeManager) -> Self {
        Self(manager)
    }
}

impl Processor for TimecodeProcessor {
    fn pre_process(&mut self, _context: &mut dyn ProcessingContext) {
        self.0.advance_timecodes();
    }
}
