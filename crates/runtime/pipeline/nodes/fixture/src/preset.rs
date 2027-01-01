use itertools::Itertools;
use mizer_fixtures::manager::FixtureManager;
use mizer_fixtures::programmer::{Preset, PresetId, PresetValue};
use mizer_node::edge::Edge;
use mizer_node::*;
use serde::{Deserialize, Serialize};
use std::str::FromStr;
use crate::issues::MissingPresetIssue;

const CALL_PORT: &str = "Call";
const COLOR_OUTPUT: &str = "Color";
const VALUE_OUTPUT: &str = "Value";

#[derive(Debug, Clone, Deserialize, Serialize, PartialEq, Eq)]
pub struct PresetNode {
    pub id: PresetId,
}

impl Default for PresetNode {
    fn default() -> Self {
        Self {
            id: PresetId::Intensity(0),
        }
    }
}

impl ConfigurableNode for PresetNode {
    fn settings(&self, injector: &Injector) -> Vec<NodeSetting> {
        let manager = injector.get::<FixtureManager>().unwrap();
        let intensities = convert_presets_to_select_variants(manager.presets.intensity_presets());
        let shutters = convert_presets_to_select_variants(manager.presets.shutter_presets());
        let colors = convert_presets_to_select_variants(manager.presets.color_presets());
        let positions = convert_presets_to_select_variants(manager.presets.position_presets());
        let presets = vec![
            SelectVariant::Group {
                label: "Intensity".to_string().into(),
                children: intensities,
            },
            SelectVariant::Group {
                label: "Shutter".to_string().into(),
                children: shutters,
            },
            SelectVariant::Group {
                label: "Color".to_string().into(),
                children: colors,
            },
            SelectVariant::Group {
                label: "Position".to_string().into(),
                children: positions,
            },
        ];

        let id = self.id.to_string();

        vec![setting!(select "Preset", id, presets)]
    }

    fn update_setting(&mut self, setting: NodeSetting) -> anyhow::Result<()> {
        update!(select setting, "Preset", self.id, |id: String| {
            if let Some(id) = id.strip_prefix("Preset I.").and_then(|v| u32::from_str(v.trim()).ok()) {
                Ok(PresetId::Intensity(id))
            }else if let Some(id) = id.strip_prefix("Preset C.").and_then(|v| u32::from_str(v.trim()).ok()) {
                Ok(PresetId::Color(id))
            }else if let Some(id) = id.strip_prefix("Preset P.").and_then(|v| u32::from_str(v.trim()).ok()) {
                Ok(PresetId::Position(id))
            }else if let Some(id) = id.strip_prefix("Preset S.").and_then(|v| u32::from_str(v.trim()).ok()) {
                Ok(PresetId::Shutter(id))
            }else {
                anyhow::bail!("Invalid PresetId")
            }
        });

        update_fallback!(setting)
    }
}

impl PipelineNode for PresetNode {
    fn details(&self) -> NodeDetails {
        NodeDetails {
            node_type_name: "Preset".into(),
            preview_type: PreviewType::None,
            category: NodeCategory::Fixtures,
        }
    }

    fn display_name(&self, injector: &Injector) -> String {
        if let Some(label) = injector
            .get::<FixtureManager>()
            .and_then(|manager| manager.presets.get(&self.id))
            .and_then(|preset| preset.label().cloned())
        {
            format!("Preset ({label})")
        } else {
            format!("Preset (ID {})", self.id)
        }
    }

    fn list_ports(&self, _injector: &Injector) -> Vec<(PortId, PortMetadata)> {
        let mut ports = vec![input_port!(CALL_PORT, PortType::Single)];

        match self.id {
            PresetId::Color(_) => ports.push(output_port!(COLOR_OUTPUT, PortType::Color)),
            PresetId::Intensity(_) | PresetId::Shutter(_) => {
                ports.push(output_port!(VALUE_OUTPUT, PortType::Single))
            }
            PresetId::Position(_) => {}
        }

        ports
    }

    fn node_type(&self) -> NodeType {
        NodeType::Preset
    }
}

impl ProcessingNode for PresetNode {
    type State = Edge;

    fn process(&self, context: &impl NodeContext, state: &mut Self::State) -> anyhow::Result<()> {
        if let Some(fixture_manager) = context.try_inject::<FixtureManager>() {
            let mut programmer = fixture_manager.get_programmer_mut();
            if let Some(value) = context.read_port(CALL_PORT) {
                if let Some(true) = state.update(value) {
                    programmer.call_preset(self.id);
                }
            }

            match self.id {
                PresetId::Color(id) => {
                    if let Some(preset) = fixture_manager.presets.color.get(&id) {
                        if let PresetValue::Universal((red, green, blue, amber)) = preset.value {
                            let color = Color::rgb_amber(red, green, blue, amber);
                            context.write_port(COLOR_OUTPUT, color);
                        }
                    }else {
                        context.report_issue(MissingPresetIssue(self.id));
                    }
                }
                PresetId::Intensity(id) => {
                    if let Some(preset) = fixture_manager.presets.intensity.get(&id) {
                        if let PresetValue::Universal(value) = preset.value {
                            context.write_port(VALUE_OUTPUT, value);
                        }
                    }else {
                        context.report_issue(MissingPresetIssue(self.id));
                    }
                }
                PresetId::Shutter(id) => {
                    if let Some(preset) = fixture_manager.presets.shutter.get(&id) {
                        if let PresetValue::Universal(value) = preset.value {
                            context.write_port(VALUE_OUTPUT, value);
                        }
                    }else {
                        context.report_issue(MissingPresetIssue(self.id));
                    }
                }
                _ => {}
            }
        }

        Ok(())
    }

    fn create_state(&self) -> Self::State {
        Default::default()
    }
}

fn convert_presets_to_select_variants<TValue>(
    presets: Vec<(PresetId, Preset<TValue>)>,
) -> Vec<SelectVariant> {
    presets
        .into_iter()
        .filter(|(_, preset)| matches!(preset.value, PresetValue::Universal(_)))
        .sorted_by(|(lhs, _), (rhs, _)| lhs.cmp(rhs))
        .map(|(id, preset)| SelectVariant::Item {
            value: id.to_string().into(),
            label: preset.label.unwrap_or_else(|| id.to_string()).into(),
        })
        .collect()
}
