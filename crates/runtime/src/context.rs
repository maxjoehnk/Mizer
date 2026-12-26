use std::fmt::{Debug, Formatter};

use mizer_clock::ClockFrame;
use mizer_node::{IssuesStorage, RuntimeIssue};
use mizer_processing::{Injector, ProcessingContext};

pub struct CoordinatorRuntimeContext<'a> {
    pub fps: f64,
    pub master_clock: ClockFrame,
    pub injector: &'a mut Injector,
}

impl<'a> Debug for CoordinatorRuntimeContext<'a> {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("CoordinatorRuntimeContext")
            .field("fps", &self.fps)
            .field("master_clock", &self.master_clock)
            .finish()
    }
}

impl<'a> ProcessingContext for CoordinatorRuntimeContext<'a> {
    fn fps(&self) -> f64 {
        self.fps
    }

    fn master_clock(&self) -> ClockFrame {
        self.master_clock
    }

    fn injector(&self) -> &Injector {
        self.injector
    }

    fn injector_mut(&mut self) -> &mut Injector {
        self.injector
    }

    fn report_issue(&mut self, issue: Box<dyn RuntimeIssue>) {
        let issues_storage = self.injector.get_mut::<IssuesStorage>().expect("Issues Storage is missing");
        issues_storage.add_issue(issue);
    }
}
