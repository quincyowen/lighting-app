import { actionRequest } from "./api.js";

function idOption(label) {
	return { id: "id", type: "textinput", label, default: "", useVariables: true };
}

function levelOption() {
	return { id: "level", type: "number", label: "Level %", default: 100, min: 0, max: 100 };
}

export function UpdateActions(self) {
	const send = async (actionId, options) => {
		const request = actionRequest(actionId, options, self.state);
		if (request) await self.send(request);
	};
	self.setActionDefinitions({
		fire_cue: {
			name: "Fire Cue",
			options: [idOption("Cue id or name")],
			callback: async (event) => send("fire_cue", event.options),
		},
		release_cue: {
			name: "Release Cue",
			options: [idOption("Cue id or name")],
			callback: async (event) => send("release_cue", event.options),
		},
		fire_playback: {
			name: "Fire Playback",
			options: [idOption("Playback id or name")],
			callback: async (event) => send("fire_playback", event.options),
		},
		release_playback: {
			name: "Release Playback",
			options: [idOption("Playback id or name")],
			callback: async (event) => send("release_playback", event.options),
		},
		set_fader: {
			name: "Set Fader",
			options: [idOption("Playback id or name"), levelOption()],
			callback: async (event) => send("set_fader", event.options),
		},
		fire_button: {
			name: "Fire Live Button",
			options: [idOption("Button id, title, or playback")],
			callback: async (event) => send("fire_button", event.options),
		},
		release_button: {
			name: "Release Live Button",
			options: [idOption("Button id, title, or playback")],
			callback: async (event) => send("release_button", event.options),
		},
		toggle_button: {
			name: "Toggle Live Button",
			options: [idOption("Button id, title, or playback")],
			callback: async (event) => send("toggle_button", event.options),
		},
		set_group: {
			name: "Set Group Master",
			options: [idOption("Group id or name"), levelOption()],
			callback: async (event) => send("set_group", event.options),
		},
		blackout: {
			name: "Set Blackout",
			options: [{ id: "on", type: "checkbox", label: "Blackout on", default: true }],
			callback: async (event) => send("blackout", event.options),
		},
		blackout_toggle: {
			name: "Toggle Blackout",
			options: [],
			callback: async () => send("blackout_toggle", {}),
		},
	});
}
