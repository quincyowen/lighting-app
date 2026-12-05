/** Pure request, feedback, variable, and preset data for the Lighting App connection. */

export const DEFAULT_HOST = "127.0.0.1";
export const DEFAULT_PORT = 8721;

export const actionIds = [
	"fire_cue",
	"release_cue",
	"fire_playback",
	"release_playback",
	"set_fader",
	"fire_button",
	"release_button",
	"toggle_button",
	"set_group",
	"blackout",
	"blackout_toggle",
];

export const feedbackIds = ["cue_active", "playback_active", "button_active", "blackout", "fader_above"];

export function baseURL(config = {}) {
	const host = config.host || DEFAULT_HOST;
	const port = Number(config.port || DEFAULT_PORT);
	return `http://${host}:${port}`;
}

export function eventsURL(config = {}) {
	const host = config.host || DEFAULT_HOST;
	const port = Number(config.port || DEFAULT_PORT);
	return `ws://${host}:${port}/api/v1/events`;
}

export function clamp01(value) {
	const number = Number(value);
	if (!Number.isFinite(number)) return null;
	return Math.min(1, Math.max(0, number));
}

/** Companion faders are entered as 0...100. The console wants 0...1. */
export function percentToLevel(percent) {
	return clamp01(Number(percent) / 100);
}

export function actionRequest(actionId, options = {}, state = null) {
	const id = String(options.id ?? "").trim();
	switch (actionId) {
		case "fire_cue":
			return { method: "POST", path: "/api/v1/cues/fire", body: { id } };
		case "release_cue":
			return { method: "POST", path: "/api/v1/cues/release", body: { id } };
		case "fire_playback":
			return { method: "POST", path: "/api/v1/playbacks/fire", body: { id } };
		case "release_playback":
			return { method: "POST", path: "/api/v1/playbacks/release", body: { id } };
		case "set_fader":
			return { method: "POST", path: "/api/v1/playbacks/fader", body: { id, level: percentToLevel(options.level) } };
		case "fire_button":
			return { method: "POST", path: "/api/v1/buttons/fire", body: { id } };
		case "release_button":
			return { method: "POST", path: "/api/v1/buttons/release", body: { id } };
		case "toggle_button":
			return {
				method: "POST",
				path: buttonActive(state, id) ? "/api/v1/buttons/release" : "/api/v1/buttons/fire",
				body: { id },
			};
		case "set_group":
			return { method: "POST", path: "/api/v1/groups/master", body: { id, level: percentToLevel(options.level) } };
		case "blackout":
			return { method: "POST", path: "/api/v1/blackout", body: { on: options.on !== false && options.on !== 0 } };
		case "blackout_toggle":
			return { method: "POST", path: "/api/v1/blackout", body: {} };
		default:
			return null;
	}
}

export function stateFromMessage(message) {
	if (!message || typeof message !== "object") return null;
	if (message.type === "state" && message.state) return message.state;
	if (message.type === "result" && message.body?.state) return message.body.state;
	if (Array.isArray(message.cues) && Array.isArray(message.playbacks)) return message;
	return null;
}

function same(item, id) {
	if (!item || id == null || id === "") return false;
	const needle = String(id).toLowerCase();
	return item.id === id || String(item.name || item.title || "").toLowerCase() === needle;
}

export function cueActive(state, id) {
	return (state?.cues || []).some((cue) => same(cue, id) && cue.active);
}

export function playbackActive(state, id) {
	return (state?.playbacks || []).some((item) => same(item, id) && item.active);
}

export function buttonActive(state, id) {
	return (state?.buttons || []).some((item) => (same(item, id) || item.playbackId === id) && item.active);
}

export function playbackLevel(state, id) {
	const item = (state?.playbacks || []).find((entry) => same(entry, id));
	return item ? Number(item.fader) : null;
}

export function feedbackValue(feedbackId, options = {}, state = null) {
	const id = options.id;
	switch (feedbackId) {
		case "cue_active":
			return cueActive(state, id);
		case "playback_active":
			return playbackActive(state, id);
		case "button_active":
			return buttonActive(state, id);
		case "blackout":
			return state?.blackout === true;
		case "fader_above": {
			const level = playbackLevel(state, id);
			return level != null && level * 100 >= Number(options.level ?? 0);
		}
		default:
			return false;
	}
}

export function sanitizeId(id) {
	const cleaned = String(id || "")
		.replace(/[^A-Za-z0-9_]/g, "_")
		.replace(/^_+/, "");
	return cleaned || "item";
}

export function variableDefinitions(state) {
	const definitions = {
		blackout: { name: "Blackout" },
		grand_master: { name: "Grand master" },
		page: { name: "Live page" },
	};
	for (const playback of state?.playbacks || []) {
		const key = sanitizeId(playback.id);
		definitions[`playback_${key}_active`] = { name: `${playback.name} active` };
		definitions[`playback_${key}_fader`] = { name: `${playback.name} fader` };
		definitions[`playback_${key}_cue`] = { name: `${playback.name} cue` };
	}
	for (const button of state?.buttons || []) {
		definitions[`button_${sanitizeId(button.id)}_active`] = { name: `${button.title} active` };
	}
	for (const group of state?.groups || []) {
		definitions[`group_${sanitizeId(group.id)}_master`] = { name: `${group.name} master` };
	}
	for (const cue of state?.cues || []) {
		definitions[`cue_${sanitizeId(cue.id)}_active`] = { name: `${cue.name} active` };
	}
	return definitions;
}

export function variableValues(state) {
	const values = {
		blackout: state?.blackout ? "on" : "off",
		grand_master: state?.grandMaster ?? "",
		page: state?.page ?? "",
	};
	for (const playback of state?.playbacks || []) {
		const key = sanitizeId(playback.id);
		values[`playback_${key}_active`] = playback.active ? "1" : "0";
		values[`playback_${key}_fader`] = playback.fader;
		values[`playback_${key}_cue`] = playback.cueName || "";
	}
	for (const button of state?.buttons || []) {
		values[`button_${sanitizeId(button.id)}_active`] = button.active ? "1" : "0";
	}
	for (const group of state?.groups || []) {
		values[`group_${sanitizeId(group.id)}_master`] = group.master;
	}
	for (const cue of state?.cues || []) {
		values[`cue_${sanitizeId(cue.id)}_active`] = cue.active ? "1" : "0";
	}
	return values;
}

const text = (value) => ({ text: value, size: "18", color: 0xffffff, bgcolor: 0x1d2430, alignment: "center:center" });
const onStyle = { bgcolor: 0x1f8a4c, color: 0xffffff };
const offStyle = { bgcolor: 0x8a2a2a, color: 0xffffff };

function step(actionId, options) {
	return { down: [{ actionId, options }], up: [] };
}

export function presetCatalog() {
	const presets = {
		fire_cue: {
			type: "simple",
			name: "Fire cue",
			keywords: ["go", "cue"],
			style: text("Fire\nCue"),
			steps: [step("fire_cue", { id: "" })],
			feedbacks: [{ feedbackId: "cue_active", options: { id: "" }, style: onStyle }],
		},
		release_cue: {
			type: "simple",
			name: "Release cue",
			style: text("Release\nCue"),
			steps: [step("release_cue", { id: "" })],
			feedbacks: [],
		},
		fire_playback: {
			type: "simple",
			name: "Fire playback",
			style: text("Fire\nPlayback"),
			steps: [step("fire_playback", { id: "" })],
			feedbacks: [{ feedbackId: "playback_active", options: { id: "" }, style: onStyle }],
		},
		release_playback: {
			type: "simple",
			name: "Release playback",
			style: text("Release\nPlayback"),
			steps: [step("release_playback", { id: "" })],
			feedbacks: [],
		},
		fader_full: {
			type: "simple",
			name: "Fader full",
			style: text("Fader\n100"),
			steps: [step("set_fader", { id: "", level: 100 })],
			feedbacks: [{ feedbackId: "fader_above", options: { id: "", level: 99 }, style: onStyle }],
		},
		fader_out: {
			type: "simple",
			name: "Fader out",
			style: text("Fader\n0"),
			steps: [step("set_fader", { id: "", level: 0 })],
			feedbacks: [],
		},
		toggle_button: {
			type: "simple",
			name: "Toggle live button",
			style: text("Toggle\nButton"),
			steps: [step("toggle_button", { id: "" })],
			feedbacks: [{ feedbackId: "button_active", options: { id: "" }, style: onStyle }],
		},
		fire_button: {
			type: "simple",
			name: "Fire live button",
			style: text("Fire\nButton"),
			steps: [step("fire_button", { id: "" })],
			feedbacks: [{ feedbackId: "button_active", options: { id: "" }, style: onStyle }],
		},
		release_button: {
			type: "simple",
			name: "Release live button",
			style: text("Release\nButton"),
			steps: [step("release_button", { id: "" })],
			feedbacks: [],
		},
		blackout: {
			type: "simple",
			name: "Blackout",
			style: text("Blackout"),
			steps: [step("blackout_toggle", {})],
			feedbacks: [{ feedbackId: "blackout", options: {}, style: offStyle }],
		},
		group_full: {
			type: "simple",
			name: "Group master full",
			style: text("Group\n100"),
			steps: [step("set_group", { id: "", level: 100 })],
			feedbacks: [],
		},
		group_out: {
			type: "simple",
			name: "Group master out",
			style: text("Group\n0"),
			steps: [step("set_group", { id: "", level: 0 })],
			feedbacks: [],
		},
	};
	const structure = [
		{ id: "cues", name: "Cues", definitions: ["fire_cue", "release_cue"] },
		{ id: "playbacks", name: "Playbacks", definitions: ["fire_playback", "release_playback", "fader_full", "fader_out"] },
		{ id: "buttons", name: "Live buttons", definitions: ["toggle_button", "fire_button", "release_button"] },
		{ id: "masters", name: "Masters", definitions: ["blackout", "group_full", "group_out"] },
	];
	return { structure, presets };
}
