/// 木桩测试配置交互
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
if (setup_tip_timer > 0) setup_tip_timer--;
if (!mouse_check_button_pressed(mb_left)) exit;

if (point_in_rectangle(mx, my, back_rect[0], back_rect[1], back_rect[2], back_rect[3]))
{
    global.dummy_mode = false;
    global.moon_saved = global.party;
    global.moon_back = true;
    room_goto(Room2);
    exit;
}

if (point_in_rectangle(mx, my, start_rect[0], start_rect[1], start_rect[2], start_rect[3]))
{
    var has_enemy = false;
    for (var check_i = 0; check_i < 3; check_i++)
        if (global.dummy_enemy_setup[check_i] != -1) has_enemy = true;
    if (!has_enemy)
    {
        setup_tip = "至少选择一个敌人";
        setup_tip_timer = 90;
        exit;
    }
    global.dummy_mode = true;
    global.card_collection = build_card_pool(global.party);
    global.encounter = { start: [], reinf: [] };
    global.party_hp = [];
    global.party_max_hp = [];
    for (var p = 0; p < array_length(global.party); p++)
    {
        var mhp = character_base_max_hp(character_get_num(global.party[p]));
        array_push(global.party_hp, mhp);
        array_push(global.party_max_hp, mhp);
    }
    room_goto(rm_battle);
    exit;
}

for (var i = 0; i < 3; i++)
{
    var r = slot_rects[i];
    if (!point_in_rectangle(mx, my, r[0], r[1], r[2], r[3])) continue;

    var current = global.dummy_enemy_setup[i];
    var idx = 0;
    for (var j = 0; j < array_length(monster_choices); j++)
        if (monster_choices[j] == current) { idx = j; break; }

    // 左侧箭头切换上一个敌人，右侧箭头切换下一个；点击卡片主体仍向后切换。
    var prev_left = r[0] + 675;
    var prev_right = r[0] + 720;
    var next_left = r[0] + 735;
    var next_right = r[0] + 780;
    if (point_in_rectangle(mx, my, prev_left, r[1] + 25, prev_right, r[3] - 25))
        idx = (idx - 1 + array_length(monster_choices)) mod array_length(monster_choices);
    else
        idx = (idx + 1) mod array_length(monster_choices);

    global.dummy_enemy_setup[i] = monster_choices[idx];
    setup_tip = "";
    setup_tip_timer = 0;
    break;
}
