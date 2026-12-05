import assert from "node:assert/strict";
import test from "node:test";
import { appearance, endpoint, levelAfterTicks, requestFor, stateFromMessage } from "../com.lightingapp.control.sdPlugin/bin/lighting.js";

const state = {
	blackout: false,
	cues: [{ id: "intro", name: "Intro", active: true }],
	playbacks: [{ id: "look", name: "Look", active: true, fader: 0.4, cueName: "Intro" }],
	buttons: [{ id: "btn-look", title: "Look", playbackId: "look", active: true }],
};

test("the plugin talks to localhost by default", () => {
	const where = endpoint({});
	assert.equal(where.http, "http://127.0.0.1:8721");
	assert.equal(where.ws, "ws://127.0.0.1:8721/api/v1/events");
});

test("fire cue, toggle button, and fader dial build API calls", () => {
	assert.deepEqual(requestFor("fireCue", { cue: "intro" }), {
		method: "POST",
		path: "/api/v1/cues/fire",
		body: { id: "intro" },
	});
	assert.equal(requestFor("toggleButton", { button: "btn-look" }, state).path, "/api/v1/buttons/release");
	assert.equal(requestFor("toggleButton", { button: "house" }, state).path, "/api/v1/buttons/fire");
	const raised = requestFor("fader", { playback: "look", ticks: 2 }, state);
	assert.equal(raised.body.level, 0.5);
	assert.equal(requestFor("fader", { playback: "look", ticks: 20 }, state).body.level, 1);
	assert.equal(requestFor("fader", { playback: "look", level: 1 }, null).body.level, 1);
	assert.equal(levelAfterTicks(0.02, -1), 0);
});

test("keys and the dial show active and level", () => {
	assert.deepEqual(appearance("fireCue", { cue: "intro" }, state), { title: "Intro", state: 1, value: "ON" });
	assert.equal(appearance("fireCue", { cue: "outro" }, state).state, 0);
	assert.equal(appearance("toggleButton", { button: "Look" }, state).state, 1);
	const dial = appearance("fader", { playback: "look" }, state);
	assert.equal(dial.title, "Look");
	assert.equal(dial.value, "40%");
	assert.equal(dial.percent, 40);
	assert.equal(stateFromMessage({ type: "state", state }).playbacks[0].fader, 0.4);
});
