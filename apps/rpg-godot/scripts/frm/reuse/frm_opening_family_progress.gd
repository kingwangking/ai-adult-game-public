extends RefCounted
## Chapter-one family and third-uncle progression decisions.
## Dialogue presentation, Host events, rewards, and Save ownership stay with World.

static func family_dialogue_state(campaign: FRMCampaignState) -> StringName:
	if campaign == null or not is_instance_valid(campaign):
		return &"invalid_campaign"
	if not campaign.has_flag("frm_gathered_firewood") or not campaign.has_flag("frm_gathered_red_berries"):
		return &"gathering_incomplete"
	if campaign.has_flag("frm_spoke_with_family"):
		return &"already_completed"
	return &"ready"

static func complete_family_dialogue(campaign: FRMCampaignState, matching_dialogue: bool) -> StringName:
	if campaign == null or not is_instance_valid(campaign):
		return &"invalid_campaign"
	if not matching_dialogue:
		return &"unrelated_dialogue"
	if campaign.has_flag("frm_spoke_with_family"):
		return &"already_completed"
	campaign.set_flag("frm_spoke_with_family")
	return &"completed"

static func third_uncle_visit_state(campaign: FRMCampaignState) -> StringName:
	if campaign == null or not is_instance_valid(campaign):
		return &"invalid_campaign"
	if not campaign.has_flag("frm_gathered_firewood") \
		or not campaign.has_flag("frm_gathered_red_berries") \
		or not campaign.has_flag("frm_spoke_with_family"):
		return &"family_incomplete"
	if campaign.has_flag("frm_third_uncle_visit"):
		return &"already_visited"
	return &"ready"

static func third_uncle_prompt_available(campaign: FRMCampaignState) -> bool:
	return campaign != null and is_instance_valid(campaign) \
		and campaign.has_flag("frm_spoke_with_family") \
		and not campaign.has_flag("frm_third_uncle_visit")

static func commit_third_uncle_visit(campaign: FRMCampaignState) -> bool:
	if third_uncle_visit_state(campaign) != &"ready":
		return false
	return campaign.set_flag("frm_third_uncle_visit")
