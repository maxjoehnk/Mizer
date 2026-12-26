use std::fmt::Formatter;
use mizer_fixtures::{FixtureId, GroupId};
use mizer_fixtures::programmer::PresetId;
use mizer_node::{IssueLevel, RuntimeIssue};

pub struct MissingFixtureIssue(pub(crate) FixtureId);

impl RuntimeIssue for MissingFixtureIssue {
    fn level(&self) -> IssueLevel {
        IssueLevel::Error
    }
}

impl std::fmt::Display for MissingFixtureIssue {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        write!(f, "Missing fixture {}", self.0)
    }
}

pub struct MissingGroupIssue(pub(crate) GroupId);

impl RuntimeIssue for MissingGroupIssue {
    fn level(&self) -> IssueLevel {
        IssueLevel::Error
    }
}

impl std::fmt::Display for MissingGroupIssue {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        write!(f, "Missing group {}", self.0)
    }
}

pub struct MissingPresetIssue(pub(crate) PresetId);

impl RuntimeIssue for MissingPresetIssue {
    fn level(&self) -> IssueLevel {
        IssueLevel::Error
    }
}

impl std::fmt::Display for MissingPresetIssue {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        write!(f, "Missing preset {}", self.0)
    }
}
