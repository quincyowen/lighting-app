import streamDeck, { SingletonAction } from "@elgato/streamdeck";
import WebSocket from "ws";
import { appearance, endpoint, requestFor, stateFromMessage } from "./lighting.js";

const shown = new Map();
let socket = null;
let socketURL = "";
let state = null;
let retry = null;

class FireCue extends SingletonAction {
	manifestId = "com.lightingapp.fire-cue";
	async onWillAppear(ev) {
		track(ev, "fireCue");
	}
	async onWillDisappear(ev) {
		shown.delete(ev.action.id);
	}
	async onDidReceiveSettings(ev) {
		track(ev, "fireCue");
	}
	async onKeyDown(ev) {
		await post(requestFor("fireCue", ev.payload.settings || {}), ev.payload.settings || {});
	}
}

class ToggleButton extends SingletonAction {
	manifestId = "com.lightingapp.toggle-button";
	async onWillAppear(ev) {
		track(ev, "toggleButton");
	}
	async onWillDisappear(ev) {
		shown.delete(ev.action.id);
	}
	async onDidReceiveSettings(ev) {
		track(ev, "toggleButton");
	}
	async onKeyDown(ev) {
		const settings = ev.payload.settings || {};
		await post(requestFor("toggleButton", settings, state), settings);
	}
}

class FaderDial extends SingletonAction {
	manifestId = "com.lightingapp.fader-dial";
	async onWillAppear(ev) {
		track(ev, "fader");
	}
	async onWillDisappear(ev) {
		shown.delete(ev.action.id);
	}
	async onDidReceiveSettings(ev) {
		track(ev, "fader");
	}
	async onDialRotate(ev) {
		const settings = { ...(ev.payload.settings || {}), ticks: ev.payload.ticks };
		await post(requestFor("fader", settings, state), ev.payload.settings || {});
	}
	async onDialDown(ev) {
		const settings = { ...(ev.payload.settings || {}), level: 1 };
		await post(requestFor("fader", settings, null), ev.payload.settings || {});
	}
}

function track(ev, kind) {
	const settings = ev.payload?.settings || {};
	shown.set(ev.action.id, { action: ev.action, kind, settings });
	connect(endpoint(settings).ws);
	if (state) void paint(ev.action, kind, settings, state);
}

function connect(url) {
	if (socket && socketURL === url && socket.readyState === WebSocket.OPEN) return;
	socketURL = url;
	if (socket) socket.close();
	const next = new WebSocket(url);
	socket = next;
	next.on("message", (data) => {
		let message;
		try {
			message = JSON.parse(String(data));
		} catch {
			return;
		}
		const nextState = stateFromMessage(message);
		if (!nextState) return;
		state = nextState;
		for (const entry of shown.values()) void paint(entry.action, entry.kind, entry.settings, state);
	});
	next.on("close", () => {
		if (socket !== next) return;
		if (retry) clearTimeout(retry);
		retry = setTimeout(() => connect(socketURL), 2000);
	});
}

async function post(request, settings) {
	if (!request) return;
	const url = `${endpoint(settings).http}${request.path}`;
	try {
		const response = await fetch(url, {
			method: request.method,
			headers: { "content-type": "application/json" },
			body: JSON.stringify(request.body ?? {}),
		});
		const message = JSON.parse(await response.text());
		const nextState = stateFromMessage(message);
		if (nextState) {
			state = nextState;
			for (const entry of shown.values()) void paint(entry.action, entry.kind, entry.settings, state);
		}
	} catch (error) {
		streamDeck.logger.error(String(error));
	}
}

async function paint(action, kind, settings, current) {
	const view = appearance(kind, settings, current);
	if (kind === "fader") {
		await action.setFeedback({ title: view.title, value: view.value, indicator: view.percent });
		return;
	}
	await action.setTitle(view.title);
	await action.setState(view.state);
}

streamDeck.actions.registerAction(new FireCue());
streamDeck.actions.registerAction(new ToggleButton());
streamDeck.actions.registerAction(new FaderDial());
streamDeck.connect();
