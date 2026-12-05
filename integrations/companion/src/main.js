import { InstanceBase, InstanceStatus, Regex } from "@companion-module/base";
import { UpgradeScripts } from "./upgrades.js";
import { UpdateActions } from "./actions.js";
import { UpdateFeedbacks } from "./feedbacks.js";
import { UpdatePresets } from "./presets.js";
import { UpdateVariableDefinitions, pushVariableValues } from "./variables.js";
import { DEFAULT_HOST, DEFAULT_PORT, eventsURL, stateFromMessage } from "./api.js";

export { UpgradeScripts };

export default class ModuleInstance extends InstanceBase {
	constructor(internal) {
		super(internal);
		this.config = {};
		this.state = null;
		this.socket = null;
		this.retry = null;
	}

	async init(config) {
		this.config = config;
		this.updateStatus(InstanceStatus.Connecting);
		this.updateActions();
		this.updateFeedbacks();
		this.updateVariableDefinitions();
		this.updatePresets();
		this.connect();
	}

	async destroy() {
		this.close();
	}

	async configUpdated(config) {
		this.config = config;
		this.connect();
	}

	getConfigFields() {
		return [
			{
				type: "static-text",
				id: "info",
				label: "Lighting App",
				width: 12,
				value: "Talks to the console on this machine. The app listens on 127.0.0.1 port 8721.",
			},
			{
				type: "textinput",
				id: "host",
				label: "Host",
				width: 8,
				default: DEFAULT_HOST,
				regex: Regex.IP,
			},
			{
				type: "textinput",
				id: "port",
				label: "Port",
				width: 4,
				default: String(DEFAULT_PORT),
				regex: Regex.PORT,
			},
		];
	}

	updateActions() {
		UpdateActions(this);
	}

	updateFeedbacks() {
		UpdateFeedbacks(this);
	}

	updateVariableDefinitions() {
		UpdateVariableDefinitions(this);
	}

	updatePresets() {
		UpdatePresets(this);
	}

	applyState(state) {
		this.state = state;
		this.updateVariableDefinitions();
		pushVariableValues(this);
		this.checkAllFeedbacks();
	}

	connect() {
		this.close();
		const url = eventsURL(this.config);
		this.updateStatus(InstanceStatus.Connecting, url);
		let socket;
		try {
			socket = new WebSocket(url);
		} catch (error) {
			this.updateStatus(InstanceStatus.ConnectionFailure, String(error));
			this.scheduleRetry();
			return;
		}
		this.socket = socket;
		socket.addEventListener("open", () => {
			this.updateStatus(InstanceStatus.Ok);
		});
		socket.addEventListener("message", (event) => {
			let message;
			try {
				message = JSON.parse(String(event.data));
			} catch {
				return;
			}
			const state = stateFromMessage(message);
			if (state) this.applyState(state);
		});
		socket.addEventListener("close", () => {
			if (this.socket !== socket) return;
			this.updateStatus(InstanceStatus.Disconnected, "Reconnecting");
			this.scheduleRetry();
		});
		socket.addEventListener("error", () => {
			this.updateStatus(InstanceStatus.ConnectionFailure, "Control API unreachable");
		});
	}

	scheduleRetry() {
		if (this.retry) return;
		this.retry = setTimeout(() => {
			this.retry = null;
			if (this.socket && this.socket.readyState === WebSocket.OPEN) return;
			this.connect();
		}, 2000);
	}

	close() {
		if (this.retry) {
			clearTimeout(this.retry);
			this.retry = null;
		}
		const socket = this.socket;
		this.socket = null;
		if (socket) {
			socket.close();
		}
	}

	async send(request) {
		if (!request) return;
		const url = `${this.httpBase()}${request.path}`;
		try {
			const response = await fetch(url, {
				method: request.method,
				headers: { "content-type": "application/json" },
				body: request.method === "GET" ? undefined : JSON.stringify(request.body ?? {}),
			});
			const text = await response.text();
			if (!response.ok) {
				this.log("warn", `${request.method} ${request.path} ${response.status} ${text}`);
				return;
			}
			let message;
			try {
				message = JSON.parse(text);
			} catch {
				return;
			}
			const state = stateFromMessage(message) || message.state;
			if (state && state.playbacks) this.applyState(state);
		} catch (error) {
			this.log("error", String(error));
			this.updateStatus(InstanceStatus.ConnectionFailure, "Control API unreachable");
		}
	}

	httpBase() {
		const host = this.config?.host || DEFAULT_HOST;
		const port = Number(this.config?.port || DEFAULT_PORT);
		return `http://${host}:${port}`;
	}
}
