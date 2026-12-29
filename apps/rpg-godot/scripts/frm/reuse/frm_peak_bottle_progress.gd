extends RefCounted
## Chapter-ten Red Water Peak bottle trigger and one-time campaign receipt.
## Health, item, XP, Host presentation, and Save work stay with World.

static func discovery_state(campaign: FRMCampaignState) -> StringName:
	if campaign == null or not is_instance_valid(campaign):
		return &"invalid_campaign"
	if not campaign.has_flag("frm_mo_refused_weapon_lessons") \
		or not campaign.has_flag("frm_zhang_tie_observed_bout"):
		return &"prerequisites_incomplete"
	if campaign.has_flag("frm_green_bottle_found"):
		return &"already_found"
	return &"ready"

static func commit_discovery(campaign: FRMCampaignState) -> bool:
	if discovery_state(campaign) != &"ready":
		return false
	campaign.set_flag("frm_green_bottle_found")
	campaign.set_flag("frm_peak_foot_injury")
	return true

static func complete_chapter(campaign: FRMCampaignState) -> bool:
	if campaign == null or not is_instance_valid(campaign) \
		or not campaign.has_flag("frm_green_bottle_found") \
		or campaign.has_flag("frm_chapter_two_complete"):
		return false
	return campaign.set_flag("frm_chapter_two_complete")
