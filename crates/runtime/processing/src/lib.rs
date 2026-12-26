use std::fmt::Debug;

pub use mizer_clock::ClockFrame;
pub use mizer_debug_ui::{DebugUi, DebugUiDrawHandle, DebugUiPane, NodeStateAccess};
pub use mizer_injector::{Inject, Injector};
use mizer_issues::RuntimeIssue;

/// Priorities define execution order. Higher => later execution
#[derive(Default, Debug, Clone, Copy)]
pub struct ProcessorPriorities {
    pub pre_process: i32,
    pub process: i32,
    pub post_process: i32,
}

pub trait Processor {
    fn priorities(&self) -> ProcessorPriorities {
        ProcessorPriorities::default()
    }

    fn pre_process(&mut self, context: &mut dyn ProcessingContext) {}
    fn process(&mut self, context: &mut dyn ProcessingContext) {}
    fn post_process(&mut self, context: &mut dyn ProcessingContext) {}
}

impl<T: Processor + 'static> From<T> for Box<dyn Processor>
where
    Self: Sized,
{
    fn from(processor: T) -> Self {
        Box::new(processor)
    }
}

pub trait ProcessingContext: Debug {
    fn fps(&self) -> f64;
    fn master_clock(&self) -> ClockFrame;
    fn injector(&self) -> &Injector;
    fn injector_mut(&mut self) -> &mut Injector;
    fn report_issue(&mut self, issue: Box<dyn RuntimeIssue>);
}
