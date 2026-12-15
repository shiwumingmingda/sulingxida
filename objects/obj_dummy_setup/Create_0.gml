/// 木桩测试配置
display_set_gui_size(room_width, room_height);
if (!variable_global_exists("dummy_enemy_setup") || array_length(global.dummy_enemy_setup) != 3)
    global.dummy_enemy_setup = [MonsterId.DUMMY, -1, -1];
global.dummy_mode = false;
monster_choices = [
    -1, MonsterId.DUMMY, MonsterId.STONE, MonsterId.FIREFLY, MonsterId.ROBBER,
    MonsterId.CURSER, MonsterId.INK_BIRD, MonsterId.INK_PIG, MonsterId.INK_FISH,
    MonsterId.INK_WOLF, MonsterId.INK_FROG
];
slot_names = ["前场", "后场上方", "后场下方"];
slot_rects = [];
for (var i = 0; i < 3; i++)
{
    var yy = 280 + i * 165;
    slot_rects[i] = [560, yy, 1360, yy + 110];
}
start_rect = [760, 850, 1120, 930];
back_rect = [120, 850, 460, 930];
setup_tip = "";
setup_tip_timer = 0;
