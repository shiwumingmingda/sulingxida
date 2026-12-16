/// 普通 Draw：背景（100）之后、角色与敌人（0）之前。
if (discover_active || scry_active || discard_choice_active || pile_view_active || turn_state=="reward") exit;
for (var gi=0;gi<array_length(su_ground_fx);gi++)
    fx_su_ground(su_ground_fx[gi],false);

if (su_ward_age>=0 && char_is_alive(char_1) && get_status(char_1,StatusType.LAVA_WARD)>0)
    fx_su_ward_floor(char_1.x,char_1.bbox_bottom,clamp(char_1.sprite_width*0.39,48,117),su_ward_age);