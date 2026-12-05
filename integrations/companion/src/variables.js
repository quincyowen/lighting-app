import { variableDefinitions, variableValues } from "./api.js";

export function UpdateVariableDefinitions(self) {
	self.setVariableDefinitions(variableDefinitions(self.state));
}

export function pushVariableValues(self) {
	self.setVariableValues(variableValues(self.state));
}
