/** Requests and key appearance for the Stream Deck plugin. No Elgato imports, so the tests can run anywhere. */

export const DEFAULT_HOST = "127.0.0.1";
export const DEFAULT_PORT = 8721;

export function endpoint(settings = {}) {
	const host = settings.host || DEFAULT_HOST;
	const port = Number(settings.port || DEFAULT_PORT);
	return {
		host,
		port,
		http: `http://${host}:${port}`,
		ws: `ws://${host}:${port}/api/v1/events`,
	};
}

export function clamp01(value) {
	const number = Number(value);
	if (!Number.isFinite(number)) return 0;
	return Math.min(1, Math.max(0, number));
}

export function levelAfterTicks(level, ticks, step = 0.05) {
	const next = Number(level) + Number(ticks) * step;
	return clamp01(Math.round(next * 1000) / 1000);
}

function same(item, id) {
	if (!item || id == null || id === "") return false;
	const needle = String(id).toLowerCase();
	return item.id === id || String(item.name || item.title || "").toLowerCase() === needle;
}

export function findCue(state, id) {
	return (state?.cues || []).find((item) => same(item, id)) || null;
}

export function findPlayback(state, id) {
	return (state?.playbacks || []).find((item) => same(item, id)) || null;
}

export function findButton(state, id) {
	return (state?.buttons || []).find((item) => same(item, id) || item.playbackId === id) || null;
}

export function stateFromMessage(message) {
	if (!message || typeof message !== "object") return null;
	if (message.type === "state" && message.state) return message.state;
	if (message.type === "result" && message.body?.state) return message.body.state;
	if (Array.isArray(message.playbacks) && Array.isArray(message.cues)) return message;
	return null;
}

export function requestFor(kind, settings = {}, state = null) {
	switch (kind) {
		case "fireCue":
			return { method: "POST", path: "/api/v1/cues/fire", body: { id: settings.cue || "" } };
		case "toggleButton": {
			const id = settings.button || "";
			const active = findButton(state, id)?.active === true;
			return { method: "POST", path: active ? "/api/v1/buttons/release" : "/api/v1/buttons/fire", body: { id } };
		}
		case "fader": {
			const current = findPlayback(state, settings.playback)?.fader ?? 0;
			const level = settings.ticks == null ? clamp01(settings.level) : levelAfterTicks(current, settings.ticks);
			return { method: "POST", path: "/api/v1/playbacks/fader", body: { id: settings.playback || "", level } };
		}
		default:
			return null;
	}
}

function percent(level) {
	return `${Math.round(clamp01(level) * 100)}%`;
}

/** What a key or dial should show for the latest console state. */
export function appearance(kind, settings = {}, state = null) {
	if (kind === "fireCue") {
		const cue = findCue(state, settings.cue);
		const active = cue?.active === true;
		return { title: cue?.name || settings.cue || "Cue", state: active ? 1 : 0, value: active ? "ON" : "OFF" };
	}
	if (kind === "toggleButton") {
		const button = findButton(state, settings.button);
		const active = button?.active === true;
		return { title: button?.title || settings.button || "Button", state: active ? 1 : 0, value: active ? "ON" : "OFF" };
	}
	const playback = findPlayback(state, settings.playback);
	const level = playback?.fader ?? 0;
	return {
		title: playback?.name || settings.playback || "Fader",
		state: level > 0 ? 1 : 0,
		value: percent(level),
		percent: Math.round(clamp01(level) * 100),
	};
}
