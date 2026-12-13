/// obj_card_parent - Draw

var card_spr = card_get_rarity_sprite(id, sprite_index);

// 合成特效：只使用 GML 绘图指令，不依赖额外 SPR。
if (variable_instance_exists(id, "merge_fx_start_time")
&& variable_instance_exists(id, "merge_fx_duration"))
{
    var merge_elapsed = current_time - merge_fx_start_time;
    var merge_progress = clamp(merge_elapsed / merge_fx_duration, 0, 1);

    if (merge_elapsed >= 0 && merge_progress < 1)
    {
        var merge_fade = 1 - merge_progress;

        // 两道错相位的金色能量环向外扩散。
        for (var merge_ring = 0; merge_ring < 2; merge_ring++)
        {
            var ring_phase = frac(merge_elapsed / 620 + merge_ring * 0.5);
            var ring_radius = 18 + ring_phase * 92;
            draw_set_alpha((1 - ring_phase) * 0.72 * merge_fade);
            draw_set_color(make_color_rgb(255, 205, 90));
            draw_circle(x, y, ring_radius, true);
        }

        // 中心柔和光团与一圈亮核。
        draw_set_alpha(0.16 * merge_fade);
        draw_set_color(make_color_rgb(255, 205, 90));
        draw_circle(x, y, 30 + 12 * merge_fade, false);
        draw_set_alpha(0.9 * merge_fade);
        draw_set_color(make_color_rgb(255, 250, 215));
        draw_circle(x, y, 5 + 7 * merge_fade, false);

        // 八道放射光线。


        for (var ray = 0; ray < 8; ray++)
        {
            var ray_angle = ray * 45 + merge_elapsed * 0.12;
            var ray_inner = 10 + merge_progress * 12;
            var ray_outer = 28 + merge_progress * 58;
            draw_set_alpha(0.8 * merge_fade);
            draw_set_color(make_color_rgb(255, 225, 145));
            draw_line_width(
                x + lengthdir_x(ray_inner, ray_angle),
                y + lengthdir_y(ray_inner, ray_angle),
                x + lengthdir_x(ray_outer, ray_angle),
                y + lengthdir_y(ray_outer, ray_angle),
                3
            );
        }

        // 星芒向外飞散，并逐渐淡出。
        for (var spark = 0; spark < 10; spark++)
        {
            var spark_angle = spark * 36 + merge_elapsed * 0.035;
            var spark_radius = 16 + merge_progress * 72 + (spark mod 3) * 5;
            var spark_x = x + lengthdir_x(spark_radius, spark_angle);
            var spark_y = y + lengthdir_y(spark_radius, spark_angle);
            draw_set_alpha(merge_fade);
            draw_set_color(make_color_rgb(255, 235, 165));
            draw_circle(spark_x, spark_y, 2 + 2 * merge_fade, false);
        }
    }
}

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
    // 使用与卡牌贴图相同的局部坐标变换（包含精灵原点、缩放和扇形旋转），
    // 让连携光效始终贴合倾斜的卡牌，而不是围绕实例中心画正放矩形。
    var sprite_w = max(1, sprite_get_width(card_spr));
    var sprite_h = max(1, sprite_get_height(card_spr));

    for (var pulse_index = 0; pulse_index < 2; pulse_index++)
    {
        var phase = frac(current_time / 1100 + pulse_index * 0.5);
        var spread = 4 + phase * 18;
        var alpha = 0.85 * (1 - phase);
        var pad_x = spread / sprite_w;
        var pad_y = spread / sprite_h;

        var p1 = card_local_to_world(card_spr, x, y, image_xscale, image_yscale, image_angle, -pad_x, -pad_y);
        var p2 = card_local_to_world(card_spr, x, y, image_xscale, image_yscale, image_angle, 1 + pad_x, -pad_y);
        var p3 = card_local_to_world(card_spr, x, y, image_xscale, image_yscale, image_angle, 1 + pad_x, 1 + pad_y);
        var p4 = card_local_to_world(card_spr, x, y, image_xscale, image_yscale, image_angle, -pad_x, 1 + pad_y);

        draw_set_alpha(alpha);
        draw_set_color(make_color_rgb(105, 205, 255));
        draw_line_width(p1[0], p1[1], p2[0], p2[1], 3);
        draw_line_width(p2[0], p2[1], p3[0], p3[1], 3);
        draw_line_width(p3[0], p3[1], p4[0], p4[1], 3);
        draw_line_width(p4[0], p4[1], p1[0], p1[1], 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

if (card_spr == sprite_index)
    draw_self();
else
    draw_sprite_ext(card_spr, image_index, x, y,
        image_xscale, image_yscale, image_angle, c_white, image_alpha);
if (image_alpha > 0)
{
    card_draw_text(id, card_spr, x, y, image_xscale, image_yscale, image_angle);
    card_draw_merge_frame(id, card_spr, x, y, image_xscale, image_yscale, image_angle);
}
