class_name SimResult
extends RefCounted

## Typed command result. UI reads ok and error_key; it never invents rules.

var ok: bool = true
var error_key: String = ""


static func success() -> SimResult:
	return SimResult.new()


static func fail(key: String) -> SimResult:
	var result: SimResult = SimResult.new()
	result.ok = false
	result.error_key = key
	return result
