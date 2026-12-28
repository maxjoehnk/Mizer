use crate::OscConnectionManager;
use mizer_issues::IssueLevel;
use mizer_module::{Inject, ProcessingContext, Processor};

pub struct OscProcessor;

impl Processor for OscProcessor {
    fn pre_process(&mut self, context: &mut dyn ProcessingContext) {
        let connection_manager = context.injector().inject::<OscConnectionManager>();
        if !connection_manager.broken_connections.is_empty() {
            context.report_issue(Box::new(BrokenOscConnectionIssue));
        }
    }
}

mizer_issues::issue!(BrokenOscConnectionIssue, IssueLevel::Error, "Unable to bind OSC connection");
