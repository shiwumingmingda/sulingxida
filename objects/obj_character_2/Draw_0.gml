/// obj_character_2 - Draw

// 先画角色本体和血条（父类的 Draw）
event_inherited();

if (is_dead) exit;

// 星光：血条右侧的圆形徽章；本回合已用过星光时变灰
var bar_x = x - hp_bar_width * 0.5;
var bar_y = y + hp_bar_offset_y + 60;

var star_x = bar_x + hp_bar_width + 30;
var star_y = bar_y + hp_bar_height * 0.5;

draw_set_alpha(0.92);
draw_set_color(UI_BG_DEEP);
draw_circle(star_x, star_y, 19, false);
draw_set_alpha(1);
draw_set_color(starlight_used ? UI_LINE : UI_GOLD);
draw_circle(star_x, star_y, 19, true);
draw_circle(star_x, star_y, 18, true);

var star_s = 30 / max(sprite_get_width(spr_star), sprite_get_height(spr_star));
draw_sprite_ext(spr_star, 0,
    star_x - (sprite_get_width(spr_star) * 0.5 - sprite_get_xoffset(spr_star)) * star_s,
    star_y - (sprite_get_height(spr_star) * 0.5 - sprite_get_yoffset(spr_star)) * star_s,
    star_s, star_s, 0, starlight_used ? c_gray : c_white, 1);

// 图标中间显示数字
draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
ui_text(star_x, star_y + 1, string(starlight), 0.75, UI_TEXT, UI_BG_DEEP, 1.3);

// 恢复默认设置
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
