use std::ffi::CStr;
use std::ops::Deref;
use std::os::raw::c_char;
use std::sync::Arc;
use crate::types::FFIFromPointer;

pub trait FFIApi {
    fn count_issues(&self) -> CountIssuesResult;

    fn count_node_issues(&self, path: &str) -> CountIssuesResult;
}

pub struct FFIApiHandle(Box<dyn FFIApi>);

impl FFIApiHandle {
    pub fn new<F: FFIApi + 'static>(api: F) -> Self {
        Self(Box::new(api))
    }
}

impl Deref for FFIApiHandle {
    type Target = Box<dyn FFIApi>;

    fn deref(&self) -> &Self::Target {
        &self.0
    }
}

#[no_mangle]
pub extern "C" fn count_issues(ptr: *const FFIApiHandle) -> CountIssuesResult {
    let ffi = Arc::from_pointer(ptr);
    let result = ffi.count_issues();
    std::mem::forget(ffi);

    result
}

#[no_mangle]
pub extern "C" fn count_node_issues(ptr: *const FFIApiHandle, path: *const c_char) -> CountIssuesResult {
    let path = unsafe { CStr::from_ptr(path) };
    let path = path.to_str().unwrap();
    let ffi = Arc::from_pointer(ptr);
    let result = ffi.count_node_issues(path);
    std::mem::forget(ffi);

    result
}

#[repr(C)]
pub struct CountIssuesResult {
    pub infos: u32,
    pub warnings: u32,
    pub errors: u32,
}
