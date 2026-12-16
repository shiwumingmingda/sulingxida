if (variable_instance_exists(id, "cast_fx") && cast_fx.timer < show_at) exit;
/// obj_damage_text - Draw

// 最后 20 帧逐渐变透明
var a = clamp(life / 20, 0, 1);

// 刚出现时放大，再回落到正常大小
var pop = clamp((60 - life) / 8, 0, 1);
var s = 2.0 + (1 - pop) * 0.9;

draw_set_alpha(a);
draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// 深色描边 + 彩色正文
ui_text(x, y, text, s, col, UI_BG_DEEP, 1.2 * s);

// 恢复默认设置
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
