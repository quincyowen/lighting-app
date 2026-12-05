import { feedbackValue } from "./api.js";

function idOption(label) {
	return { id: "id", type: "textinput", label, default: "", useVariables: true };
}

const lit = { bgcolor: 0x1f8a4c, color: 0xffffff };

export function UpdateFeedbacks(self) {
	const check = (feedback) => feedbackValue(feedback.feedbackId || feedback.type, feedback.options, self.state);
	self.setFeedbackDefinitions({
		cue_active: {
			name: "Cue active",
			type: "boolean",
			defaultStyle: lit,
			options: [idOption("Cue id or name")],
			callback: check,
		},
		playback_active: {
			name: "Playback active",
			type: "boolean",
			defaultStyle: lit,
			options: [idOption("Playback id or name")],
			callback: check,
		},
		button_active: {
			name: "Live button active",
			type: "boolean",
			defaultStyle: lit,
			options: [idOption("Button id, title, or playback")],
			callback: check,
		},
		blackout: {
			name: "Blackout",
			type: "boolean",
			defaultStyle: { bgcolor: 0x8a2a2a, color: 0xffffff },
			options: [],
			callback: check,
		},
		fader_above: {
			name: "Fader at or above",
			type: "boolean",
			defaultStyle: lit,
			options: [
				idOption("Playback id or name"),
				{ id: "level", type: "number", label: "Percent", default: 1, min: 0, max: 100 },
			],
			callback: check,
		},
	});
}
