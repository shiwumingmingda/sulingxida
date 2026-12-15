/// obj_enemy_1 - Draw

if (monster_id == MonsterId.DUMMY)
{
    // 木桩Boss：纯代码绘制（底座 + 立柱 + 横臂 + 圆头），精灵只用来提供碰撞范围
    var wood = make_color_rgb(150, 105, 60);
    var wood_dark = make_color_rgb(98, 66, 36);
    var wood_light = make_color_rgb(192, 148, 94);

    // 底座
    draw_set_color(wood_dark);
    draw_ellipse(x - 96, y + 72, x + 96, y + 116, false);

    // 立柱
    draw_set_color(wood);
    draw_rectangle(x - 26, y - 78, x + 26, y + 96, false);
    draw_set_color(wood_light);
    draw_rectangle(x - 26, y - 78, x - 12, y + 96, false);

    // 横臂
    draw_set_color(wood);
    draw_rectangle(x - 118, y - 40, x + 118, y - 10, false);
    draw_set_color(wood_dark);
    draw_rectangle(x - 118, y - 18, x + 118, y - 10, false);

    // 圆头
    draw_set_color(wood);
    draw_circle(x, y - 100, 46, false);
    draw_set_color(wood_light);
    draw_circle(x - 14, y - 114, 16, false);

    // 草绳
    draw_set_color(make_color_rgb(214, 194, 124));
    draw_rectangle(x - 28, y + 16, x + 28, y + 26, false);
    draw_rectangle(x - 28, y + 34, x + 28, y + 44, false);

    draw_set_color(c_white);
}
else
{
    draw_self();
}

draw_set_font(global.chinese_font);

var bar_w = hp_bar_width;
var bar_h = hp_bar_height;
var bar_x = x - bar_w * 0.5;
var bar_y = y + hp_bar_offset_y;

// 掉血残影：平滑跟随当前生命
if (!variable_instance_exists(id, "hp_shown")) hp_shown = hp;
hp_shown = lerp(hp_shown, hp, 0.14);
if (abs(hp_shown - hp) < 0.5) hp_shown = hp;

// 血条与数字
ui_hp_bar(bar_x, bar_y, bar_w, bar_h, clamp(hp / max_hp, 0, 1), clamp(hp_shown / max_hp, 0, 1));
ui_hp_text(x, bar_y + bar_h * 0.5, hp, max_hp);

// 护甲：血条下方的一排徽章（通用 / 物理 / 魔法）；状态图标放在它下面
var status_y = bar_y + bar_h + 8;

if (draw_unit_armor_bar(id, bar_x, status_y, bar_w, bar_h))
{
    status_y += bar_h + 7;
}

draw_status_icons(id, bar_x, status_y);

// 头顶：下一个行动的意图（图标 + 数字）
draw_monster_intent(id);