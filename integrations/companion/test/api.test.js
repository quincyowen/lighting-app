import assert from "node:assert/strict";
import test from "node:test";
import {
	actionIds,
	actionRequest,
	baseURL,
	eventsURL,
	feedbackIds,
	feedbackValue,
	percentToLevel,
	presetCatalog,
	stateFromMessage,
	variableDefinitions,
	variableValues,
} from "../src/api.js";

const state = {
	blackout: false,
	grandMaster: 0.8,
	page: 1,
	cues: [{ id: "intro", name: "Intro", active: true, playbackId: "look" }],
	playbacks: [{ id: "look", name: "Look", active: true, fader: 0.4, cueName: "Intro" }],
	buttons: [{ id: "btn-look", title: "Look", playbackId: "look", active: true, level: 0.4 }],
	groups: [{ id: "front", name: "Front", master: 0.25 }],
};

test("defaults stay on localhost", () => {
	assert.equal(baseURL(), "http://127.0.0.1:8721");
	assert.equal(eventsURL({ host: "127.0.0.1", port: "8721" }), "ws://127.0.0.1:8721/api/v1/events");
});

test("actions build the control API calls", () => {
	assert.deepEqual(actionRequest("fire_cue", { id: "intro" }), {
		method: "POST",
		path: "/api/v1/cues/fire",
		body: { id: "intro" },
	});
	assert.deepEqual(actionRequest("release_playback", { id: "look" }).path, "/api/v1/playbacks/release");
	assert.equal(actionRequest("set_fader", { id: "look", level: 40 }).body.level, 0.4);
	assert.equal(percentToLevel(0), 0);
	assert.equal(percentToLevel(150), 1);
	assert.equal(actionRequest("blackout", { on: false }).body.on, false);
	assert.deepEqual(actionRequest("blackout_toggle", {}).body, {});
	assert.equal(actionRequest("toggle_button", { id: "btn-look" }, state).path, "/api/v1/buttons/release");
	assert.equal(actionRequest("toggle_button", { id: "btn-look" }, { buttons: [] }).path, "/api/v1/buttons/fire");
	assert.equal(actionRequest("set_group", { id: "front", level: 25 }).body.level, 0.25);
});

test("feedbacks and variables follow active and level", () => {
	assert.equal(feedbackValue("cue_active", { id: "Intro" }, state), true);
	assert.equal(feedbackValue("playback_active", { id: "look" }, state), true);
	assert.equal(feedbackValue("button_active", { id: "look" }, state), true);
	assert.equal(feedbackValue("blackout", {}, state), false);
	assert.equal(feedbackValue("fader_above", { id: "look", level: 50 }, state), false);
	assert.equal(feedbackValue("fader_above", { id: "look", level: 40 }, state), true);
	const values = variableValues(state);
	assert.equal(values.blackout, "off");
	assert.equal(values.playback_look_fader, 0.4);
	assert.equal(values.playback_look_cue, "Intro");
	assert.equal(values.button_btn_look_active, "1");
	assert.equal(values.group_front_master, 0.25);
	assert.equal(values.cue_intro_active, "1");
	assert.ok(variableDefinitions(state).playback_look_active);
});

test("state messages unwrap pushes and command results", () => {
	assert.equal(stateFromMessage({ type: "state", state }).cues[0].id, "intro");
	assert.equal(stateFromMessage({ type: "result", body: { state } }).playbacks[0].id, "look");
	assert.equal(stateFromMessage({ cues: [], playbacks: [] }).cues.length, 0);
	assert.equal(stateFromMessage({ type: "result", body: {} }), null);
});

test("presets only reference real actions and feedbacks", () => {
	const { structure, presets } = presetCatalog();
	const listed = structure.flatMap((section) => section.definitions);
	assert.deepEqual(new Set(listed), new Set(Object.keys(presets)));
	for (const preset of Object.values(presets)) {
		for (const step of preset.steps) {
			for (const action of [...step.down, ...step.up]) {
				assert.ok(actionIds.includes(action.actionId), action.actionId);
			}
		}
		for (const feedback of preset.feedbacks) {
			assert.ok(feedbackIds.includes(feedback.feedbackId), feedback.feedbackId);
		}
	}
});
