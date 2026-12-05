import { presetCatalog } from "./api.js";

export function UpdatePresets(self) {
	const { structure, presets } = presetCatalog();
	self.setPresetDefinitions(structure, presets);
}
