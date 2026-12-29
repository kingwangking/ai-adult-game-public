class_name FRMPracticeSession
extends RefCounted
## Transient phase/feedback only. The consumer dispatches requests to its Host bridge.
var profile: FRMPracticeProfile
var beat := 0
var hits := 0
var active := false
var pending_event := ""

func _init(configuration: FRMPracticeProfile = null) -> void:
	profile = configuration if configuration != null else FRMPracticeProfile.new()

func begin() -> bool:
	if not profile.validation_error().is_empty() or not pending_event.is_empty():
		return false
	beat = 0
	hits = 0
	active = true
	return true

func record_breath(on_time: bool) -> bool:
	if not active:
		return false
	beat += 1
	if on_time:
		hits += 1
	if beat >= profile.breath_count:
		active = false
	return true

func is_on_time(elapsed: float) -> bool:
	return is_finite(elapsed) and absf(elapsed - profile.beat_center) <= profile.beat_tolerance

func request(event: String, committed: Callable, busy: bool) -> bool:
	if busy or not pending_event.is_empty() or not profile.validation_error().is_empty() or not profile.event_prerequisites.has(event) or not committed.is_valid():
		return false
	var prerequisite: String = profile.event_prerequisites[event]
	if not bool(committed.call(prerequisite, profile.prerequisite_flags[prerequisite])):
		return false
	pending_event = event
	return true

func release_request() -> void:
	pending_event = ""

func cancel() -> void:
	active = false
	beat = 0
	hits = 0
