/// 木桩测试配置界面
draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(20, 25, 40));
draw_rectangle(0, 0, room_width, room_height, false);
draw_set_color(c_white);
draw_text_transformed(room_width * 0.5, 95, "木桩测试配置", 1.8, 1.8, 0);
draw_set_color(make_color_rgb(185, 198, 218));
draw_text(room_width * 0.5, 165, "点击每个站位切换敌人；可重复选择，也可以设为空位");
for (var i = 0; i < 3; i++)
{
    var r = slot_rects[i];
    draw_set_color(make_color_rgb(43, 54, 75));
    draw_rectangle(r[0], r[1], r[2], r[3], false);
    draw_set_color(make_color_rgb(120, 150, 190));
    draw_rectangle(r[0], r[1], r[2], r[3], true);
    var mid = global.dummy_enemy_setup[i];
    var label = (mid == -1) ? "空位" : monster_name(mid);
    draw_set_color(c_white);
    draw_text(r[0] + 210, (r[1] + r[3]) * 0.5, slot_names[i]);
    draw_text(r[0] + 570, (r[1] + r[3]) * 0.5, label);
    draw_text(r[2] - 120, (r[1] + r[3]) * 0.5, "点击切换  >");
}
draw_set_color(make_color_rgb(75, 105, 155));
draw_rectangle(back_rect[0], back_rect[1], back_rect[2], back_rect[3], false);
draw_rectangle(start_rect[0], start_rect[1], start_rect[2], start_rect[3], false);
draw_set_color(c_white);
draw_text((back_rect[0]+back_rect[2])*0.5, (back_rect[1]+back_rect[3])*0.5, "返回选人");
draw_text((start_rect[0]+start_rect[2])*0.5, (start_rect[1]+start_rect[3])*0.5, "开始测试");
if (setup_tip_timer > 0)
{
    draw_set_color(make_color_rgb(255, 120, 120));
    draw_text(room_width * 0.5, 800, setup_tip);
}
draw_set_halign(fa_left);
draw_set_valign(fa_top);
