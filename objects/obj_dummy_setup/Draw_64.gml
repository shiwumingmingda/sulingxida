/// 木桩测试配置界面
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// 深色背景与顶部装饰
draw_set_color(make_color_rgb(14, 20, 34));
draw_rectangle(0, 0, room_width, room_height, false);
draw_set_color(make_color_rgb(28, 39, 59));
draw_rectangle(0, 0, room_width, 210, false);
draw_set_color(make_color_rgb(77, 105, 145));
draw_rectangle(0, 205, room_width, 208, false);

draw_set_color(c_white);
draw_text_transformed(room_width * 0.5, 82, "木桩测试配置", 1.8, 1.8, 0);
draw_set_color(make_color_rgb(174, 192, 218));
draw_text(room_width * 0.5, 145, "配置敌方阵型 · 可重复选择同一种敌人 · 空位不会生成敌人");

// 左侧：战场站位示意图
var map_x1 = 125;
var map_y1 = 270;
var map_x2 = 445;
var map_y2 = 765;
draw_set_color(make_color_rgb(24, 34, 51));
draw_rectangle(map_x1, map_y1, map_x2, map_y2, false);
draw_set_color(make_color_rgb(66, 91, 126));
draw_rectangle(map_x1, map_y1, map_x2, map_y2, true);
draw_set_color(make_color_rgb(198, 213, 235));
draw_text((map_x1 + map_x2) * 0.5, map_y1 + 38, "敌方阵型");

var map_cx = (map_x1 + map_x2) * 0.5;
draw_set_color(make_color_rgb(69, 91, 120));
draw_line_width(map_cx, map_y1 + 105, map_cx, map_y2 - 65, 3);

for (var i = 0; i < 3; i++)
{
    var r = slot_rects[i];
    var hovered = point_in_rectangle(mx, my, r[0], r[1], r[2], r[3]);
    var mid = global.dummy_enemy_setup[i];
    var active = mid != -1;
    var cy = (r[1] + r[3]) * 0.5;
    var node_y = (r[1] + r[3]) * 0.5;

    // 阵型示意节点
    draw_set_color(active ? make_color_rgb(80, 143, 177) : make_color_rgb(57, 67, 83));
    draw_circle(map_cx, node_y, 27, false);
    draw_set_color(active ? make_color_rgb(173, 224, 238) : make_color_rgb(112, 124, 143));
    draw_circle(map_cx, node_y, 27, true);
    draw_set_color(c_white);
    draw_text(map_cx, node_y, string(i + 1));
    draw_set_color(make_color_rgb(160, 179, 205));
    draw_text(map_cx, node_y + 43, active ? "已部署" : "空位");

    // 槽位卡片：悬停时增强边框和底色
    draw_set_color(hovered ? make_color_rgb(43, 65, 91) : make_color_rgb(29, 42, 62));
    draw_rectangle(r[0], r[1], r[2], r[3], false);
    draw_set_color(hovered ? make_color_rgb(135, 190, 225) : make_color_rgb(74, 101, 137));
    draw_rectangle(r[0], r[1], r[2], r[3], true);
    draw_set_color(active ? make_color_rgb(91, 164, 190) : make_color_rgb(91, 101, 118));
    draw_rectangle(r[0], r[1], r[0] + 7, r[3], false);

    draw_set_color(make_color_rgb(139, 161, 190));
    draw_text(r[0] + 55, cy - 23, "位置 " + string(i + 1));
    draw_set_color(c_white);
    draw_text(r[0] + 235, cy, slot_names[i]);

    draw_set_color(active ? make_color_rgb(226, 237, 248) : make_color_rgb(145, 155, 171));
    draw_text(r[0] + 535, cy, active ? monster_name(mid) : "未部署");

    // 独立的前后切换按钮，避免只能单向循环查找敌人。
    var prev_hover = point_in_rectangle(mx, my, r[0] + 675, r[1] + 25, r[0] + 720, r[3] - 25);
    var next_hover = point_in_rectangle(mx, my, r[0] + 735, r[1] + 25, r[0] + 780, r[3] - 25);
    draw_set_color(prev_hover ? make_color_rgb(73, 105, 139) : make_color_rgb(43, 59, 81));
    draw_rectangle(r[0] + 675, r[1] + 25, r[0] + 720, r[3] - 25, false);
    draw_set_color(next_hover ? make_color_rgb(73, 105, 139) : make_color_rgb(43, 59, 81));
    draw_rectangle(r[0] + 735, r[1] + 25, r[0] + 780, r[3] - 25, false);
    draw_set_color(make_color_rgb(190, 211, 235));
    draw_text(r[0] + 697, cy, "‹");
    draw_text(r[0] + 757, cy, "›");
}

// 操作说明
draw_set_halign(fa_left);
draw_set_color(make_color_rgb(145, 165, 194));
draw_text(560, 790, "点击任意站位卡片，在敌人列表中循环切换；选择到「空位」即可清除该位置。");
draw_set_halign(fa_center);

// 底部按钮
var back_hover = point_in_rectangle(mx, my, back_rect[0], back_rect[1], back_rect[2], back_rect[3]);
var start_hover = point_in_rectangle(mx, my, start_rect[0], start_rect[1], start_rect[2], start_rect[3]);
draw_set_color(back_hover ? make_color_rgb(63, 82, 111) : make_color_rgb(39, 54, 77));
draw_rectangle(back_rect[0], back_rect[1], back_rect[2], back_rect[3], false);
draw_set_color(make_color_rgb(105, 132, 169));
draw_rectangle(back_rect[0], back_rect[1], back_rect[2], back_rect[3], true);

draw_set_color(start_hover ? make_color_rgb(66, 137, 174) : make_color_rgb(42, 91, 127));
draw_rectangle(start_rect[0], start_rect[1], start_rect[2], start_rect[3], false);
draw_set_color(make_color_rgb(133, 196, 220));
draw_rectangle(start_rect[0], start_rect[1], start_rect[2], start_rect[3], true);

draw_set_color(c_white);
draw_text((back_rect[0] + back_rect[2]) * 0.5, (back_rect[1] + back_rect[3]) * 0.5, "返回选人");
draw_text((start_rect[0] + start_rect[2]) * 0.5, (start_rect[1] + start_rect[3]) * 0.5, "开始测试");

if (setup_tip_timer > 0)
{
    draw_set_color(make_color_rgb(255, 135, 125));
    draw_text(room_width * 0.5, 965, setup_tip);
}

// 恢复绘制状态
draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
