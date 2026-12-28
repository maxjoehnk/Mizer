use std::fmt::Display;
use serde_derive::{Deserialize, Serialize};
use static_assertions::assert_obj_safe;

pub struct IssuesStorage(Vec<Box<dyn RuntimeIssue>>);

impl IssuesStorage {
    pub fn new() -> Self {
        Self(Vec::default())
    }

    pub fn add_issue(&mut self, issue: Box<dyn RuntimeIssue>) {
        self.0.push(issue);
    }

    pub fn clear(&mut self) {
        self.0.clear();
    }

    pub fn iter(&self) -> impl Iterator<Item = &Box<dyn RuntimeIssue>> {
        self.0.iter()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Deserialize, Serialize)]
pub enum IssueLevel {
    Info,
    Warn,
    Error,
}

#[macro_export]
macro_rules! issue {
    ($name:ident, $level:expr, $msg:literal) => {
        pub struct $name;

        impl $crate::RuntimeIssue for $name {
            fn level(&self) -> $crate::IssueLevel {
                $level
            }
        }

        impl std::fmt::Display for $name {
            fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
                write!(f, $msg)
            }
        }
    };
}

pub trait RuntimeIssue: Display {
    fn level(&self) -> IssueLevel;
}

issue!(MissingNodeConfigurationIssue, IssueLevel::Warn, "Missing node configuration");
issue!(DeprecatedNodeIssue, IssueLevel::Info, "Deprecated node");

assert_obj_safe!(RuntimeIssue);

