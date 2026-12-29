@tool
class_name ContentProductionBatch
extends Resource
## Explicit dependency roots, never a second source of Host truth.
@export var batch_id := ""
@export var schema_version := 1
@export var content_version := "1"
@export var source_scope := "INTERNAL TECHNICAL FIXTURE · NOT CANON"
@export var roots: Array[String] = []
@export var entry_scenes: Array[String] = []
## Prospective candidate contracts, never installed into the live Host by validation.
@export var route_registry: NPSPresentationRouteRegistry
@export var event_definitions: NPSStoryEventDefinitions
## Optional historical snapshot captured with the old toolchain, never inferred from current files.
@export var frozen_snapshot: Dictionary = {}

func validation_error() -> String:
	if not batch_id.is_valid_identifier() or content_version.is_empty() or schema_version != 1:
		return "batch_identity_or_version_invalid"
	if source_scope.is_empty() or roots.is_empty():
		return "batch_scope_or_roots_missing"
	return ""
