/// obj_card_parent - Draw

// 当前手牌中若存在可触发的连携效果，绘制向外扩散的提示光环。
var combo_in_hand = false;
if (instance_exists(obj_hand_controller))
{
    for (var hi = 0; hi < array_length(obj_hand_controller.hand); hi++)
    {
        if (obj_hand_controller.hand[hi] == id)
        {
            combo_in_hand = true;
            break;
        }
    }
}

if (combo_in_hand && card_combo_effect_ready(id))
{
    var half_w = sprite_get_width(sprite_index) * abs(image_xscale) * 0.5;
    var half_h = sprite_get_height(sprite_index) * abs(image_yscale) * 0.5;
    var ca = dcos(image_angle);
    var sa = dsin(image_angle);

    // 两道错相位光环持续向外扩散，避免只出现一次的闪烁感。
    for (var pulse_index = 0; pulse_index < 2; pulse_index++)
    {
        var phase = frac(current_time / 1100 + pulse_index * 0.5);
        var spread = 4 + phase * 18;
        var alpha = 0.85 * (1 - phase);
        var hw = half_w + spread;
        var hh = half_h + spread;

        var x1 = x - hw * ca + hh * sa;
        var y1 = y - hw * sa - hh * ca;
        var x2 = x + hw * ca + hh * sa;
        var y2 = y + hw * sa - hh * ca;
        var x3 = x + hw * ca - hh * sa;
        var y3 = y + hw * sa + hh * ca;
        var x4 = x - hw * ca - hh * sa;
        var y4 = y - hw * sa + hh * ca;

        draw_set_alpha(alpha);
        draw_set_color(make_color_rgb(105, 205, 255));
        draw_line_width(x1, y1, x2, y2, 3);
        draw_line_width(x2, y2, x3, y3, 3);
        draw_line_width(x3, y3, x4, y4, 3);
        draw_line_width(x4, y4, x1, y1, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

var card_spr = card_get_rarity_sprite(id, sprite_index);
if (card_spr == sprite_index)
    draw_self();
else
    draw_sprite_ext(card_spr, image_index, x, y,
        image_xscale, image_yscale, image_angle, c_white, image_alpha);
card_draw_text(id, card_spr, x, y, image_xscale, image_yscale, image_angle);
card_draw_merge_frame(id, card_spr, x, y, image_xscale, image_yscale, image_angle);
