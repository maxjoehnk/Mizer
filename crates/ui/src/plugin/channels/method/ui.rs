use std::sync::Arc;
use async_trait::async_trait;
use nativeshell::codec::{MethodCall, MethodCallError, MethodCallResult, Value};
use nativeshell::shell::{
    AsyncMethodCallHandler, Context, EngineHandle, RegisteredAsyncMethodCallHandler
};

use mizer_api::handlers::UiHandler;
use mizer_api::RuntimeApi;
use mizer_ui_ffi::{FFIApi, FFIApiHandle, FFIToPointer};
use crate::plugin::channels::MessageExt;

#[derive(Clone)]
pub struct UiChannel<R> {
    handler: UiHandler<R>,
    ffi_api_handle: Arc<FFIApiHandle>,
}

#[async_trait(?Send)]
impl<R: RuntimeApi + 'static> AsyncMethodCallHandler for UiChannel<R> {
    async fn on_method_call(
        &self,
        call: MethodCall<Value>,
        _engine: EngineHandle,
    ) -> MethodCallResult<Value> {
        match call.method.as_str() {
            "commandLineExecute" => match call.args {
                Value::String(command) => {
                    let result = self.handler.command_line_execute(command).await;

                    match result {
                        Ok(_) => Ok(Value::Null),
                        Err(e) => Err(MethodCallError::from_code_message(
                            &format!("{e:?}"),
                            &format!("{e:?}"),
                        )),
                    }
                }
                _ => Err(MethodCallError::from_code_message(
                    "invalid-arguments",
                    "Invalid arguments",
                )),
            },
            "ffiApiHandle" => Ok(Value::I64(Arc::to_pointer(&self.ffi_api_handle) as i64)),
            "listIssues" => {
                match self.handler.list_issues() {
                    Ok(issues) => Ok(Value::List(issues.into_iter().map(|issue| issue.into_value()).collect())),
                    Err(e) => Err(MethodCallError::from_code_message(
                        &format!("{e:?}"),
                        &format!("{e:?}"),
                    )),
                }
            },
            "showTable" => match call.args {
                Value::String(name) => {
                    let tabular_data = self.handler.show_table(&name, &[]);

                    tabular_data.map(|r| r.into_value()).map_err(|e| {
                        MethodCallError::from_code_message(&format!("{e:?}"), &format!("{e}"))
                    })
                }
                Value::List(args) => match &args[..] {
                    [Value::String(name), Value::List(args)] => {
                        let args = args
                            .into_iter()
                            .filter_map(|v| {
                                if let Value::String(s) = v {
                                    Some(s)
                                } else {
                                    None
                                }
                            })
                            .collect::<Vec<_>>();
                        let tabular_data = self.handler.show_table(name, &args);

                        tabular_data.map(|r| r.into_value()).map_err(|e| {
                            MethodCallError::from_code_message(&format!("{e:?}"), &format!("{e}"))
                        })
                    }
                    _ => unreachable!("Invalid showTable call"),
                },
                _ => Err(MethodCallError::from_code_message(
                    "invalid-arguments",
                    "Invalid arguments",
                )),
            },
            _ => Err(MethodCallError::from_code_message(
                "not-implemented",
                "Not implemented",
            )),
        }
    }
}

impl<R: RuntimeApi + 'static> UiChannel<R> {
    pub fn new<F: FFIApi + 'static>(handler: UiHandler<R>, ffi_api: F) -> Self {
        Self { handler, ffi_api_handle: Arc::new(FFIApiHandle::new(ffi_api)) }
    }

    pub fn async_channel(self, context: Context) -> RegisteredAsyncMethodCallHandler<UiChannel<R>> {
        RegisteredAsyncMethodCallHandler::new(context, "mizer.live/ui", self)
    }
}
