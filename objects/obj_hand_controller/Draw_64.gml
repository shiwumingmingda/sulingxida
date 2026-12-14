draw_set_font(global.chinese_font);

// 绘制不闭合椭圆弧：GML 没有内置 draw_arc，统一用短线段近似，避免运行时把它当作未定义变量。
var _draw_vfx_ellipse_arc = function(_cx, _cy, _rx, _ry, _start, _end, _width)
{
    var _steps = max(8, ceil(abs(_end - _start) / 7));
    var _prev_x = _cx + lengthdir_x(_rx, _start);
    var _prev_y = _cy + lengthdir_y(_ry, _start);
    for (var _arc_i = 1; _arc_i <= _steps; _arc_i++)
    {
        var _arc_a = lerp(_start, _end, _arc_i / _steps);
        var _arc_x = _cx + lengthdir_x(_rx, _arc_a);
        var _arc_y = _cy + lengthdir_y(_ry, _arc_a);
        draw_line_width(_prev_x, _prev_y, _arc_x, _arc_y, _width);
        _prev_x = _arc_x;
        _prev_y = _arc_y;
    }
};
/// obj_hand_controller - Draw GUI Event

// ============================================================
// 屏幕震动：对整个 GUI 绘制应用统一矩阵偏移
// ============================================================
var _shake_x = 0;
var _shake_y = 0;
if (variable_instance_exists(id, "screen_shake_offset_x"))
{
    _shake_x = screen_shake_offset_x;
    _shake_y = screen_shake_offset_y;
}
var _gui_matrix_before_shake = matrix_get(matrix_world);
if (_shake_x != 0 || _shake_y != 0)
{
    var _gui_shake_matrix = matrix_build(_shake_x, _shake_y, 0, 0, 0, 0, 1, 1, 1);
    matrix_set(matrix_world, matrix_multiply(_gui_matrix_before_shake, _gui_shake_matrix));
}

// 按钮颜色
draw_set_color(make_color_rgb(45, 75, 110));
draw_rectangle(
    button_x1,
    button_y1,
    button_x2,
    button_y2,
    false
);

// 按钮边框
draw_set_color(make_color_rgb(130, 190, 240));
draw_rectangle(
    button_x1,
    button_y1,
    button_x2,
    button_y2,
    true
);

// 按钮文字
draw_set_color(c_white);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_text(
    (button_x1 + button_x2) * 0.5,
    (button_y1 + button_y2) * 0.5,
    "DRAW CARD"
);

// 恢复文字对齐方式
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);

/// obj_hand_controller - Draw GUI

// 左侧：抽牌按钮
draw_set_color(make_color_rgb(45, 105, 170));
draw_rectangle(
    button_x1, button_y1,
    button_x2, button_y2,
    false
);

draw_set_color(c_white);
draw_rectangle(
    button_x1, button_y1,
    button_x2, button_y2,
    true
);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_text(
    (button_x1 + button_x2) * 0.5,
    (button_y1 + button_y2) * 0.5,
    "DRAW CARD"
);

// 右侧：回合结束按钮
draw_set_color(make_color_rgb(170, 75, 55));
draw_rectangle(
    end_button_x1, end_button_y1,
    end_button_x2, end_button_y2,
    false
);

draw_set_color(c_white);
draw_rectangle(
    end_button_x1, end_button_y1,
    end_button_x2, end_button_y2,
    true
);

draw_text(
    (end_button_x1 + end_button_x2) * 0.5,
    (end_button_y1 + end_button_y2) * 0.5,
    "END TURN"
);

// 恢复默认文字对齐
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 保留原来的收起手牌提示
if (hand_collapsed)
{
    draw_set_color(make_color_rgb(50, 75, 100));
    draw_rectangle(
        room_width - 155,
        room_height - 155,
        room_width - 20,
        room_height - 20,
        false
    );

    draw_set_color(c_white);
    draw_text(
        room_width - 145,
        room_height - 145,
        "CLICK TO OPEN"
    );
}
else
{
    draw_set_color(c_white);
    draw_text(
        room_width - 155,
        room_height - 145,
        "COLLAPSE HAND"
    );
}

// 左下方两叠可点击的牌。
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
var deck_count = array_length(deck) - deck_index;
var discard_count = array_length(discard_pile);

draw_set_color(make_color_rgb(35, 65, 105));
draw_rectangle(deck_pile_x - 38, deck_pile_y - 54, deck_pile_x + 38, deck_pile_y + 54, false);
draw_set_color(make_color_rgb(130, 190, 235));
draw_rectangle(deck_pile_x - 38, deck_pile_y - 54, deck_pile_x + 38, deck_pile_y + 54, true);
draw_set_color(c_white);
draw_text(deck_pile_x, deck_pile_y - 7, "抽牌");
draw_text(deck_pile_x, deck_pile_y + 17, string(deck_count));

draw_set_color(make_color_rgb(90, 65, 65));
draw_rectangle(discard_pile_x - 38, discard_pile_y - 54, discard_pile_x + 38, discard_pile_y + 54, false);
draw_set_color(make_color_rgb(210, 155, 135));
draw_rectangle(discard_pile_x - 38, discard_pile_y - 54, discard_pile_x + 38, discard_pile_y + 54, true);
draw_set_color(c_white);
draw_text(discard_pile_x, discard_pile_y - 7, "弃牌");
draw_text(discard_pile_x, discard_pile_y + 17, string(discard_count));

draw_set_halign(fa_left);
draw_set_valign(fa_top);
// ---------------------------------
// 费用显示
// ---------------------------------
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(make_color_rgb(40, 60, 110));
draw_circle(energy_x, energy_y, 42, false);

draw_set_color(make_color_rgb(120, 190, 255));
draw_circle(energy_x, energy_y, 42, true);

draw_set_color(c_white);
draw_text_transformed(
    energy_x, energy_y,
    string(energy) + "/" + string(max_energy),
    1.5, 1.5, 0
);
draw_text(energy_x, energy_y - 60, "费用");

// ---------------------------------
// "费用不足"提示（最后 30 帧渐隐）
// ---------------------------------
if (warning_timer > 0)
{
    draw_set_alpha(clamp(warning_timer / 30, 0, 1));

    draw_set_color(c_black);
    draw_text_transformed(
        room_width * 0.5 + 2, room_height * 0.55 + 2,
        warning_text, 2, 2, 0
    );

    draw_set_color(make_color_rgb(255, 70, 70));
    draw_text_transformed(
        room_width * 0.5, room_height * 0.55,
        warning_text, 2, 2, 0
    );

    draw_set_alpha(1);
}

// 恢复默认设置
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------------------------------
// 悬停预览：在牌的上方显示清晰的正放大图
// ---------------------------------
if (hover_card != noone && instance_exists(hover_card))
{
    var hc = hover_card;

    // 取高清图；没有高清图就用牌自己的图
    var spr = card_get_preview_sprite(hc.card_id);
    if (spr == -1) spr = hc.sprite_index;
    spr = card_get_rarity_sprite(hc, spr);

    var s  = preview_height / sprite_get_height(spr);
    var pw = sprite_get_width(spr) * s;
    var ph = preview_height;

    // 预览中心：在这张牌正上方，左右不超出屏幕
    var cx = clamp(hc.rest_x, pw * 0.5, room_width - pw * 0.5);
    var cy = max(hc.bbox_top - 15 - ph * 0.5, ph * 0.5 + 10);

    // 按精灵原点换算绘制位置
    var dx = cx - (sprite_get_width(spr)  * 0.5 - sprite_get_xoffset(spr)) * s;
    var dy = cy - (sprite_get_height(spr) * 0.5 - sprite_get_yoffset(spr)) * s;

    draw_sprite_ext(spr, 0, dx, dy, s, s, 0, c_white, 1);

    // 在大卡上画文字
    card_draw_text(hc, spr, dx, dy, s, s, 0);
	card_draw_merge_frame(hc, spr, dx, dy, s, s, 0);
}

// ---------------------------------
// 指向型卡牌：绘制箭头
// ---------------------------------
if (drag_card != noone && instance_exists(drag_card))
{
    if (card_needs_target(drag_card.card_id))
    {
        var amx = device_mouse_x_to_gui(0);
        var amy = device_mouse_y_to_gui(0);

        // 鼠标下面有没有友方角色
        // 指向我方的牌高亮我方角色，指向敌方的牌高亮敌人
		var tobj = (card_target_kind(drag_card.card_id) == TargetKind.ENEMY) ? obj_enemy_1 : obj_character_1;
		var tgt = instance_position(amx, amy, tobj);
        if (card_requires_other_friend(drag_card.card_id)
        && tgt == obj_hand_controller.char_2)
            tgt = noone;

        var arrow_col = c_white;

        if (tgt != noone)
        {
            arrow_col = make_color_rgb(90, 230, 120);

            // 给目标角色画一个绿色高亮框
            draw_set_color(arrow_col);
            for (var o = 0; o < 3; o++)
            {
                draw_rectangle(
                    tgt.bbox_left - o, tgt.bbox_top - o,
                    tgt.bbox_right + o, tgt.bbox_bottom + o,
                    true
                );
            }
        }

        // 箭头从这张牌在手牌里的位置出发，指向鼠标
        draw_target_arrow(
            drag_card.rest_x, drag_card.rest_y - 70,
            amx, amy,
            arrow_col
        );

        draw_set_color(c_white);
    }
}



// 测试按钮（临时）
draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(make_color_rgb(90, 60, 130));
draw_rectangle(test_x1, test_y1, test_x2, test_y2, false);

draw_set_color(c_white);
draw_rectangle(test_x1, test_y1, test_x2, test_y2, true);
draw_text((test_x1 + test_x2) * 0.5, (test_y1 + test_y2) * 0.5, "测试：发现");

draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 怪物意图的详细说明：鼠标放在意图图标上时显示
var tmx = device_mouse_x_to_gui(0);
var tmy = device_mouse_y_to_gui(0);

for (var ti = 0; ti < array_length(enemies); ti++)
{
    if (instance_exists(enemies[ti]))
    {
        draw_monster_tooltip(enemies[ti], tmx, tmy);
    }
}

// 本回合第一张牌的费用加成提示
if (first_cost_up > 0)
{
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(255, 110, 110));
    draw_text(energy_x, energy_y - 90, "第一张牌费用+" + string(first_cost_up));
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}
// ---------------------------------
// 发现界面：暗色遮罩 + 三张备选牌
// ---------------------------------
if (discover_active)
{
    // 暗色遮罩
    draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    // 标题
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(room_width * 0.5, room_height * 0.14, "发现：选择一张牌", 1.6, 1.6, 0);

    // 三张备选牌（鼠标悬停时略微放大）
    var dmx = device_mouse_x_to_gui(0);
    var dmy = device_mouse_y_to_gui(0);

    for (var di = 0; di < array_length(discover_options); di++)
    {
        var dopt = discover_options[di];

        if (!instance_exists(dopt)) continue;

        var dk = position_meeting(dmx, dmy, dopt) ? 1.08 : 1;
        var dxs = dopt.image_xscale * dk;
        var dys = dopt.image_yscale * dk;
        var dspr = card_get_rarity_sprite(dopt, dopt.sprite_index);

        draw_sprite_ext(dspr, 0, dopt.x, dopt.y, dxs, dys, 0, c_white, 1);
        card_draw_text(dopt, dspr, dopt.x, dopt.y, dxs, dys, 0);
    }

    // 恢复默认设置
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
// ---------------------------------
// 通用手牌选择：暗色遮罩 + 可选手牌 + 确认按钮
// ---------------------------------
if (selection_active)
{
    draw_set_alpha(0.72);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);

    var select_title = "请选择手牌";
    switch (selection_action.kind)
    {
        case "fireball_aoe": select_title = "选择一张【火球】消耗"; break;
        case "wind_shield": select_title = "选择一张【风刃】消耗"; break;
                case "wind_feather": select_title = "选择一张【风刃】消耗"; break;
        case "convert_rockshield": select_title = "选择一张手牌，将其变为【岩盾】"; break;
        case "compress": select_title = "选择一张初始牌消耗"; break;
        case "topdeck_draw_three": select_title = "选择一张手牌置入牌堆顶"; break;
        case "mingche_end_turn": select_title = "明澈：选择一张手牌洗入抽牌堆（可以跳过）"; break;
    }
    draw_text_transformed(room_width * 0.5, room_height * 0.14, select_title, 1.5, 1.5, 0);

    for (var qi = 0; qi < array_length(hand); qi++)
    {
        var qcard = hand[qi];
        if (!instance_exists(qcard) || !selection_can_select(qcard)) continue;

        var selected = selection_has(qcard);
        var hovered = (qcard == selection_hover_card);
        var qy = qcard.y - (hovered ? 22 : 0);
        var qscale = hovered ? 1.12 : 1;
        var qxs = qcard.image_xscale * qscale;
        var qys = qcard.image_yscale * qscale;
        var qalpha = selected ? 1 : 0.82;
        var qspr = card_get_rarity_sprite(qcard, qcard.sprite_index);

        draw_set_alpha(qalpha);
        draw_sprite_ext(qspr, qcard.image_index,
            qcard.x, qy, qxs, qys, qcard.image_angle, c_white, 1);
        card_draw_text(qcard, qspr,
            qcard.x, qy, qxs, qys, qcard.image_angle);
        card_draw_merge_frame(qcard, qspr,
            qcard.x, qy, qxs, qys, qcard.image_angle);

        if (selected || hovered)
        {
            draw_set_alpha(1);
            var old_y = qcard.y;
            qcard.y = qy;
            draw_rotated_card_outline(qcard, qscale,
                selected ? make_color_rgb(255, 220, 90) : c_white);
            qcard.y = old_y;
        }
    }

    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(65, 125, 85));
    draw_rectangle(end_button_x1, end_button_y1, end_button_x2, end_button_y2, false);
    draw_set_color(c_white);
    draw_rectangle(end_button_x1, end_button_y1, end_button_x2, end_button_y2, true);
    draw_text((end_button_x1 + end_button_x2) * 0.5,
        (end_button_y1 + end_button_y2) * 0.5, "确定 (" +
        string(array_length(selection_cards)) + "/" +
        ((selection_max >= 999) ? "任意" : string(selection_max)) + ")");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
if (turn_state == "won" || turn_state == "lost")
{
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);

    draw_text_transformed(room_width * 0.5, room_height * 0.3,
        (turn_state == "won") ? "战斗胜利" : "战斗失败", 3, 3, 0);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------
// 战斗奖励页面：金币 + 三选一卡牌 + 跳过
// ---------------------------------
if (turn_state == "reward")
{
    draw_set_alpha(0.85);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(c_white);
    draw_text_transformed(room_width * 0.5, room_height * 0.10, "战斗胜利", 2, 2, 0);

    draw_set_color(make_color_rgb(255, 215, 90));
    draw_text_transformed(room_width * 0.5, room_height * 0.20, "获得金币 +" + string(reward_gold), 1.4, 1.4, 0);

    draw_set_color(c_white);
    draw_text(room_width * 0.5, room_height * 0.27, "选择一张卡牌加入牌组，或者跳过");

    var rmx = device_mouse_x_to_gui(0);
    var rmy = device_mouse_y_to_gui(0);

    for (var wi = 0; wi < array_length(reward_options); wi++)
    {
        var wopt = reward_options[wi];

        if (!instance_exists(wopt)) continue;

        var wk = position_meeting(rmx, rmy, wopt) ? 1.08 : 1;
        var wxs = wopt.image_xscale * wk;
        var wys = wopt.image_yscale * wk;
        var wspr = card_get_rarity_sprite(wopt, wopt.sprite_index);

        draw_sprite_ext(wspr, 0, wopt.x, wopt.y, wxs, wys, 0, c_white, 1);
        card_draw_text(wopt, wspr, wopt.x, wopt.y, wxs, wys, 0);
    }

    // 跳过按钮
    draw_set_color(make_color_rgb(80, 80, 100));
    draw_rectangle(skip_x1, skip_y1, skip_x2, skip_y2, false);
    draw_set_color(c_white);
    draw_rectangle(skip_x1, skip_y1, skip_x2, skip_y2, true);
    draw_text((skip_x1 + skip_x2) * 0.5, (skip_y1 + skip_y2) * 0.5, "跳过");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}


// ---------------------------------
// 尘：占卜界面
// ---------------------------------
if (scry_active)
{
    draw_set_alpha(0.94);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(32, 42, 65));
    draw_rectangle(room_width * 0.06, room_height * 0.12,
        room_width * 0.94, room_height * 0.53, false);
    draw_set_color(make_color_rgb(65, 45, 55));
    draw_rectangle(room_width * 0.06, room_height * 0.56,
        room_width * 0.94, room_height * 0.82, false);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(room_width * 0.5, room_height * 0.075, "占卜", 1.8, 1.8, 0);
    draw_text(room_width * 0.5, room_height * 0.16, "牌堆顶  ·  从左往右依次抽取");
    draw_text(room_width * 0.5, room_height * 0.59, "牌堆底");

    // 牌堆顶区域
    for (var i = 0; i < array_length(scry_top); i++)
    {
        var card = scry_top[i];
        if (!instance_exists(card) || card == scry_drag_card) continue;
        var card_scale = (card == scry_hover_card) ? scry_scale * 1.18 : scry_scale;
        var top_spr = card_get_rarity_sprite(card, card.sprite_index);
        draw_sprite_ext(top_spr, card.image_index, card.x, card.y,
            card_scale, card_scale, card.image_angle, c_white, 1);
        card_draw_text(card, top_spr, card.x, card.y, card_scale, card_scale, card.image_angle);
        card_draw_merge_frame(card, top_spr, card.x, card.y,
            card_scale, card_scale, card.image_angle);
    }

    // 牌堆底区域
    for (var i = 0; i < array_length(scry_bottom); i++)
    {
        var card = scry_bottom[i];
        if (!instance_exists(card) || card == scry_drag_card) continue;
        var card_scale = (card == scry_hover_card) ? scry_scale * 1.18 : scry_scale;
        var bottom_spr = card_get_rarity_sprite(card, card.sprite_index);
        draw_sprite_ext(bottom_spr, card.image_index, card.x, card.y,
            card_scale, card_scale, card.image_angle, c_white, 1);
        card_draw_text(card, bottom_spr, card.x, card.y, card_scale, card_scale, card.image_angle);
        card_draw_merge_frame(card, bottom_spr, card.x, card.y,
            card_scale, card_scale, card.image_angle);
    }

    // 正在拖动的牌绘制在最上层。
    if (instance_exists(scry_drag_card))
    {
        var card = scry_drag_card;
        var drag_spr = card_get_rarity_sprite(card, card.sprite_index);
        draw_sprite_ext(drag_spr, card.image_index, card.x, card.y,
            scry_scale, scry_scale, card.image_angle, c_white, 1);
        card_draw_text(card, drag_spr, card.x, card.y, scry_scale, scry_scale, card.image_angle);
        card_draw_merge_frame(card, drag_spr, card.x, card.y,
            scry_scale, scry_scale, card.image_angle);
    }

    // 悬停时在屏幕另一侧显示清晰的大卡预览。
    if (instance_exists(scry_hover_card) && !instance_exists(scry_drag_card))
    {
        var preview_card = scry_hover_card;
        var preview_spr = card_get_preview_sprite(preview_card.card_id);
        if (preview_spr == -1) preview_spr = preview_card.sprite_index;
        preview_spr = card_get_rarity_sprite(preview_card, preview_spr);

        var preview_h = room_height * 0.42;
        var preview_s = preview_h / sprite_get_height(preview_spr);
        var preview_w = sprite_get_width(preview_spr) * preview_s;
        var preview_cx = (preview_card.x < room_width * 0.5)
            ? room_width * 0.78 : room_width * 0.22;
        preview_cx = clamp(preview_cx, preview_w * 0.5 + 12,
            room_width - preview_w * 0.5 - 12);
        var preview_cy = room_height * 0.50;

        draw_set_alpha(0.90);
        draw_set_color(c_black);
        draw_rectangle(preview_cx - preview_w * 0.5 - 10,
            preview_cy - preview_h * 0.5 - 10,
            preview_cx + preview_w * 0.5 + 10,
            preview_cy + preview_h * 0.5 + 10, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(170, 185, 220));
        draw_rectangle(preview_cx - preview_w * 0.5 - 10,
            preview_cy - preview_h * 0.5 - 10,
            preview_cx + preview_w * 0.5 + 10,
            preview_cy + preview_h * 0.5 + 10, true);

        var preview_x = preview_cx
            - (sprite_get_width(preview_spr) * 0.5 - sprite_get_xoffset(preview_spr)) * preview_s;
        var preview_y = preview_cy
            - (sprite_get_height(preview_spr) * 0.5 - sprite_get_yoffset(preview_spr)) * preview_s;
        draw_sprite_ext(preview_spr, 0, preview_x, preview_y,
            preview_s, preview_s, 0, c_white, 1);
        card_draw_text(preview_card, preview_spr, preview_x, preview_y,
            preview_s, preview_s, 0);
        card_draw_merge_frame(preview_card, preview_spr, preview_x, preview_y,
            preview_s, preview_s, 0);
    }

    // 确认按钮
    draw_set_color(make_color_rgb(45, 105, 145));
    draw_rectangle(scry_confirm_x1, scry_confirm_y1, scry_confirm_x2, scry_confirm_y2, false);
    draw_set_color(c_white);
    draw_rectangle(scry_confirm_x1, scry_confirm_y1, scry_confirm_x2, scry_confirm_y2, true);
    draw_text((scry_confirm_x1 + scry_confirm_x2) * 0.5,
        (scry_confirm_y1 + scry_confirm_y2) * 0.5, "确认");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}


// ---------------------------------
// 拾愿：从弃牌堆随机展示五张并选择至多两张
// ---------------------------------
if (discard_choice_active)
{
    draw_set_alpha(0.94);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(room_width * 0.5, room_height * 0.16, "拾愿", 1.8, 1.8, 0);
    draw_text(room_width * 0.5, room_height * 0.25, "选择至多两张置入手牌");

    for (var i = 0; i < array_length(discard_choice_options); i++)
    {
        var opt = discard_choice_options[i];
        if (!instance_exists(opt.card)) continue;
        var card = opt.card;
        var hovered = (card == discard_choice_hover_card);
        var draw_scale = hovered ? 1.08 : 1;
        var draw_y = card.y - (hovered ? 24 : 0);
        var xs = card.image_xscale * draw_scale;
        var ys = card.image_yscale * draw_scale;
        var discard_spr = card_get_rarity_sprite(card, card.sprite_index);
        draw_sprite_ext(discard_spr, card.image_index, card.x, draw_y,
            xs, ys, card.image_angle, c_white, 1);
        card_draw_text(card, discard_spr, card.x, draw_y,
            xs, ys, card.image_angle);
        if (opt.selected || hovered)
        {
            var old_y = card.y;
            card.y = draw_y;
            draw_rotated_card_outline(card, draw_scale,
                opt.selected ? make_color_rgb(255, 220, 100) : c_white);
            card.y = old_y;
        }
        if (opt.selected)
        {
            var h = sprite_get_height(card.sprite_index) * abs(ys) * 0.5;
            draw_text(card.x, draw_y - h - 24, "已选择");
        }
    }

    draw_set_color(make_color_rgb(45, 105, 145));
    draw_rectangle(discard_choice_x1, discard_choice_y1, discard_choice_x2, discard_choice_y2, false);
    draw_set_color(c_white);
    draw_rectangle(discard_choice_x1, discard_choice_y1, discard_choice_x2, discard_choice_y2, true);
    draw_text((discard_choice_x1 + discard_choice_x2) * 0.5,
        (discard_choice_y1 + discard_choice_y2) * 0.5, "确认");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}


// 抽牌堆 / 弃牌堆内容浏览
if (pile_view_active)
{
    draw_set_alpha(0.94);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);

    var pile_title = (pile_view_type == "deck") ? "抽牌堆" : "弃牌堆";
    draw_text_transformed(room_width * 0.5, 48, pile_title, 1.8, 1.8, 0);
    draw_text(room_width * 0.5, 88,
        "共 " + string(array_length(pile_view_cards)) + " 张 · 使用鼠标滚轮浏览");

    var cols = pile_view_columns;
    var sample_w = 150;
    var sample_h = 220;
    if (array_length(pile_view_cards) > 0 && instance_exists(pile_view_cards[0]))
    {
        sample_w = sprite_get_width(pile_view_cards[0].sprite_index) * pile_view_card_scale;
        sample_h = sprite_get_height(pile_view_cards[0].sprite_index) * pile_view_card_scale;
    }

    // 固定五列：卡牌之间保留适度空隙，整组严格居中。
    var gap_x = 28;
    var column_step = sample_w + gap_x;
    var first_x = room_width * 0.5 - (cols - 1) * column_step * 0.5;
    var gap_y = max(pile_view_row_height, sample_h + 28);
    var start_y = 280;
    var bottom_limit = room_height * 0.84;
    var visible_rows = max(1, floor((bottom_limit - start_y - sample_h * 0.5) / gap_y) + 1);

    for (var i = 0; i < array_length(pile_view_cards); i++)
    {
        var preview_card = pile_view_cards[i];
        if (!instance_exists(preview_card)) continue;

        var col = i mod cols;
        var r = floor(i / cols) - pile_view_scroll;
        if (r < 0 || r >= visible_rows) continue;
        var px = first_x + col * column_step;
        var py = start_y + r * gap_y;

        var pspr = card_get_rarity_sprite(preview_card, preview_card.sprite_index);
        draw_sprite_ext(pspr, 0, px, py, pile_view_card_scale,
            pile_view_card_scale, 0, c_white, 1);
        card_draw_text(preview_card, pspr, px, py,
            pile_view_card_scale, pile_view_card_scale, 0);
    }

    draw_set_color(make_color_rgb(45, 105, 145));
    draw_rectangle(room_width * 0.42, room_height * 0.88,
        room_width * 0.58, room_height * 0.96, false);
    draw_set_color(c_white);
    draw_rectangle(room_width * 0.42, room_height * 0.88,
        room_width * 0.58, room_height * 0.96, true);
    draw_text(room_width * 0.5, room_height * 0.92, "关闭");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}


// 洗牌动画：卡背从弃牌堆旋转飞向抽牌堆。
if (shuffle_fx_timer > 0)
{
    var progress = 1 - shuffle_fx_timer / shuffle_fx_duration;
    var fade = min(1, shuffle_fx_timer / 12);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // 中央提示随动画淡入淡出。
    draw_set_alpha(fade);
    draw_set_color(c_white);
    draw_text((deck_pile_x + discard_pile_x) * 0.5,
        room_height - 210, "洗牌中…");

    for (var si = 0; si < shuffle_fx_cards; si++)
    {
        var phase = (progress * 1.8 + si / shuffle_fx_cards) mod 1;
        var wave = sin(phase * 3.14159265);
        var sx = lerp(discard_pile_x, deck_pile_x, phase);
        var sy = lerp(discard_pile_y - 25, deck_pile_y - 25, phase)
            - wave * (55 + (si mod 3) * 18);
        var card_angle = sin(phase * 3.14159265 * 2 + si) * 24;

        // 放大卡背并加入内框，避免小碎片般的视觉效果。
        draw_set_alpha(fade * 0.28);
        draw_set_color(c_black);
        draw_rectangle(sx - 27 + 5, sy - 39 + 6, sx + 27 + 5, sy + 39 + 6, false);
        draw_set_alpha(fade);
        draw_set_color(make_color_rgb(35, 58, 105));
        draw_rectangle(sx - 27, sy - 39, sx + 27, sy + 39, false);
        draw_set_color(make_color_rgb(150, 195, 245));
        draw_rectangle(sx - 27, sy - 39, sx + 27, sy + 39, true);
        draw_set_color(make_color_rgb(105, 155, 220));
        draw_rectangle(sx - 20, sy - 32, sx + 20, sy + 32, true);
        draw_set_color(c_white);
        draw_text_transformed(sx, sy, "✦", 1.15, 1.15, card_angle);
    }
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
 
// ---------------------------------
// 苏灵兮卡牌动态特效（纯 GML 绘制，无新增 Sprite）
// ---------------------------------
if (wind_feather_active && instance_exists(char_1))
{
    var aura_t = current_time / 180;
    for (var aura_i = 0; aura_i < 7; aura_i++)
    {
        var aura_a = aura_i * (360 / 7) + aura_t * 42;
        var aura_r = 62 + sin(aura_t * 2 + aura_i) * 9;
        var aura_x = char_1.x + lengthdir_x(aura_r, aura_a);
        var aura_y = char_1.y - 18 + lengthdir_y(aura_r * 0.72, aura_a);
        draw_set_alpha(0.78);
        draw_set_color(make_color_rgb(100, 230, 245));
        draw_line_width(aura_x, aura_y, aura_x + lengthdir_x(22, aura_a + 38), aura_y + lengthdir_y(22, aura_a + 38), 5);
        draw_set_color(c_white);
        draw_line_width(aura_x, aura_y, aura_x + lengthdir_x(15, aura_a + 38), aura_y + lengthdir_y(15, aura_a + 38), 2);
    }
    draw_set_alpha(1);
}

for (var vfx_draw_index = 0; vfx_draw_index < array_length(card_vfx); vfx_draw_index++)
{
    var fx = card_vfx[vfx_draw_index];
    var t = clamp(fx.timer / fx.duration, 0, 1);
    var fade_in = clamp(t * 7, 0, 1);
    var fade_out = clamp((1 - t) * 6, 0, 1);
    var alpha = min(fade_in, fade_out);
    var travel = clamp(t / 0.72, 0, 1);
    var travel_ease = travel * travel * (3 - 2 * travel);
    var px = lerp(fx.sx, fx.tx, travel_ease);
    var py = lerp(fx.sy, fx.ty, travel_ease);

    switch (fx.kind)
    {
        case "starter_upgrade":
        {
            // 四张初始牌的强化阶梯特效：
            // merge_level 1 = 初次觉醒；2 = 大幅进阶；3+ = 完全绽放。
            // 这层特效叠加在原卡牌动作上，不替换原有火球/风刃/霜落/岩盾表现。
            var upg_level = clamp(fx.merge_level, 1, 3);
            // 强化等级不再放大主体或特效半径；差异来自同一区域内的层次、速度线与环境粒子。
            var upg_scale = 1;
            var upg_power = sin(clamp(t, 0, 1) * pi);
            var upg_fade = clamp((t - 0.84) / 0.16, 0, 1);
            var upg_cx = fx.tx;
            var upg_cy = fx.ty;
            var upg_radius = 92;
            var upg_count = 6 + upg_level * 4;

            gpu_set_blendmode(1);

            switch (fx.card_id)
            {
                // 火球：烈焰由火核向外绽开，强化越高，越接近小型火焰风暴。
                case 1:
                {
                    var upg_fire_cols = [make_color_rgb(170, 35, 15),
                        make_color_rgb(245, 72, 18), make_color_rgb(255, 145, 32),
                        make_color_rgb(255, 218, 105), make_color_rgb(255, 248, 215)];
                    for (var upg_fi = 0; upg_fi < upg_count; upg_fi++)
                    {
                        var upg_fa = upg_fi * (360 / upg_count) + t * (upg_level == 1 ? 95 : 145);
                        var upg_inner = upg_radius * (0.34 + 0.08 * sin(upg_fi * 2.3));
                        var upg_outer = upg_radius * (0.88 + 0.18 * sin(t * 18 + upg_fi * 1.7));
                        var upg_fx1 = upg_cx + lengthdir_x(upg_inner, upg_fa);
                        var upg_fy1 = upg_cy + lengthdir_y(upg_inner * 0.72, upg_fa);
                        var upg_fx2 = upg_cx + lengthdir_x(upg_outer, upg_fa + 7 * sin(t * 12 + upg_fi));
                        var upg_fy2 = upg_cy + lengthdir_y(upg_outer * 0.72, upg_fa + 7 * sin(t * 12 + upg_fi));
                        var upg_fmid_x = lerp(upg_fx1, upg_fx2, 0.56) + lengthdir_x(9 * upg_scale, upg_fa + 90);
                        var upg_fmid_y = lerp(upg_fy1, upg_fy2, 0.56) + lengthdir_y(7 * upg_scale, upg_fa + 90);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.34);
                        draw_set_color(upg_fire_cols[1]);
                        draw_line_width(upg_fx1, upg_fy1, upg_fmid_x, upg_fmid_y, 13 * upg_scale);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.88);
                        draw_set_color(upg_fire_cols[2 + (upg_fi mod 2)]);
                        draw_triangle(upg_fx1, upg_fy1, upg_fmid_x, upg_fmid_y,
                            upg_fx2, upg_fy2, false);
                        draw_set_color(upg_fire_cols[3]);
                        draw_line_width(upg_fx1, upg_fy1, upg_fmid_x, upg_fmid_y, 2.2);
                        draw_set_color(upg_fire_cols[4]);
                        draw_circle(upg_fx2, upg_fy2, 1.5 + upg_level * 0.7, false);
                    }
                    // 进阶后出现反向旋转的熔火弧；三级以上再加第二层大弧与火星喷发。
                    for (var upg_fr = 0; upg_fr < upg_level; upg_fr++)
                    {
                        var upg_rr = upg_radius * (0.62 + upg_fr * 0.34);
                        var upg_start = t * (upg_fr mod 2 == 0 ? 210 : -165) + upg_fr * 118;
                        var upg_prev_x = upg_cx + lengthdir_x(upg_rr, upg_start);
                        var upg_prev_y = upg_cy + lengthdir_y(upg_rr * 0.72, upg_start);
                        for (var upg_fs = 1; upg_fs <= 18; upg_fs++)
                        {
                            var upg_a = upg_start + upg_fs * (upg_level >= 3 ? 8 : 6);
                            var upg_x = upg_cx + lengthdir_x(upg_rr + sin(upg_fs * 0.55 + t * 15) * 5, upg_a);
                            var upg_y = upg_cy + lengthdir_y(upg_rr * 0.72, upg_a);
                            draw_set_alpha(alpha * (1 - upg_fade) * (0.62 - upg_fr * 0.13));
                            draw_set_color(upg_fr == 0 ? upg_fire_cols[3] : upg_fire_cols[1]);
                            draw_line_width(upg_prev_x, upg_prev_y, upg_x, upg_y, upg_fr == 0 ? 3 : 1.8);
                            upg_prev_x = upg_x; upg_prev_y = upg_y;
                        }
                    }
                    if (upg_level >= 2)
                    {
                        var upg_ash_count = (upg_level == 2) ? 12 : 24;
                        for (var upg_ash = 0; upg_ash < upg_ash_count; upg_ash++)
                        {
                            var upg_aa = upg_ash * 137.5 + t * (upg_ash mod 2 == 0 ? -95 : 125);
                            var upg_ar = upg_radius * (0.32 + (upg_ash mod 5) * 0.13);
                            var upg_ax = upg_cx + lengthdir_x(upg_ar, upg_aa);
                            var upg_ay = upg_cy + lengthdir_y(upg_ar * 0.7, upg_aa);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.55);
                            draw_set_color(upg_fire_cols[2 + (upg_ash mod 3)]);
                            draw_line_width(upg_ax, upg_ay,
                                upg_ax + lengthdir_x(5 + (upg_ash mod 3) * 3, upg_aa + 90),
                                upg_ay + lengthdir_y(9 + (upg_ash mod 3) * 2, upg_aa + 90), 1.0 + (upg_ash mod 2));
                        }
                    }
                    if (upg_level >= 3)
                    {
                        for (var upg_fspark = 0; upg_fspark < 18; upg_fspark++)
                        {
                            var upg_sa = upg_fspark * 20 + t * 230;
                            var upg_sr = upg_radius * (0.7 + (upg_fspark mod 4) * 0.2);
                            var upg_sx = upg_cx + lengthdir_x(upg_sr, upg_sa);
                            var upg_sy = upg_cy + lengthdir_y(upg_sr * 0.72, upg_sa);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.82);
                            draw_set_color(upg_fire_cols[2 + (upg_fspark mod 3)]);
                            draw_line_width(upg_sx, upg_sy, upg_sx + lengthdir_x(13, upg_sa + 75),
                                upg_sy + lengthdir_y(8, upg_sa + 75), 2.2);
                        }
                    }
                }
                break;

                // 风刃：强化后不只是更大的斩击，而是出现羽状风痕与交错回旋风流。
                case 2:
                {
                    var upg_wind_cols = [make_color_rgb(40, 145, 190),
                        make_color_rgb(75, 205, 225), make_color_rgb(155, 240, 242),
                        make_color_rgb(225, 255, 255)];
                    for (var upg_wi = 0; upg_wi < upg_count; upg_wi++)
                    {
                        var upg_wa = upg_wi * (360 / upg_count) + t * (upg_level == 1 ? -85 : -125);
                        var upg_wr = upg_radius * (0.52 + 0.12 * sin(upg_wi * 1.8));
                        var upg_wx = upg_cx + lengthdir_x(upg_wr, upg_wa);
                        var upg_wy = upg_cy + lengthdir_y(upg_wr * 0.7, upg_wa);
                        var upg_wtx = upg_wx + lengthdir_x((27 + upg_level * 12) * upg_scale, upg_wa + 90);
                        var upg_wty = upg_wy + lengthdir_y((17 + upg_level * 8) * upg_scale, upg_wa + 90);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.28);
                        draw_set_color(upg_wind_cols[1]);
                        draw_line_width(upg_wx, upg_wy, upg_wtx, upg_wty, 11 * upg_scale);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.88);
                        draw_set_color(upg_wind_cols[2 + (upg_wi mod 2)]);
                        draw_line_width(upg_wx, upg_wy, upg_wtx, upg_wty, 3.2);
                        draw_set_color(c_white);
                        draw_line_width(upg_wx + 2, upg_wy, upg_wtx, upg_wty, 1);
                        for (var upg_wv = 1; upg_wv <= 3; upg_wv++)
                        {
                            var upg_wu = upg_wv * 0.22;
                            var upg_wbx = lerp(upg_wx, upg_wtx, upg_wu);
                            var upg_wby = lerp(upg_wy, upg_wty, upg_wu);
                            draw_set_color(upg_wind_cols[1 + (upg_wv mod 3)]);
                            draw_line_width(upg_wbx, upg_wby,
                                upg_wbx + lengthdir_x(8 + upg_wv * 2, upg_wa + 35),
                                upg_wby + lengthdir_y(5 + upg_wv, upg_wa + 35), 1.2);
                        }
                    }
                    for (var upg_warc = 0; upg_warc < upg_level; upg_warc++)
                    {
                        var upg_wrad = upg_radius * (0.72 + upg_warc * 0.42);
                        var upg_wstart = -70 + t * (upg_warc mod 2 == 0 ? 180 : -145) + upg_warc * 95;
                        var upg_wprev_x = upg_cx + lengthdir_x(upg_wrad, upg_wstart);
                        var upg_wprev_y = upg_cy + lengthdir_y(upg_wrad * 0.68, upg_wstart);
                        for (var upg_ws = 1; upg_ws <= 20; upg_ws++)
                        {
                            var upg_wangle = upg_wstart + upg_ws * 7;
                            var upg_wcur_x = upg_cx + lengthdir_x(upg_wrad + sin(t * 17 + upg_ws) * 5, upg_wangle);
                            var upg_wcur_y = upg_cy + lengthdir_y(upg_wrad * 0.68, upg_wangle);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.58);
                            draw_set_color(upg_wind_cols[upg_warc mod 3]);
                            draw_line_width(upg_wprev_x, upg_wprev_y, upg_wcur_x, upg_wcur_y, upg_warc == 0 ? 3 : 1.4);
                            upg_wprev_x = upg_wcur_x; upg_wprev_y = upg_wcur_y;
                        }
                    }
                    // 进阶风刃的重点放在刃身后方的运动空间，而不是继续加粗或放大风刃。
                    // 二级：斩击后方出现成束的短速度线，方向与飞行方向一致。
                    if (upg_level >= 2)
                    {
                        var upg_streak_count = (upg_level == 2) ? 10 : 18;
                        for (var upg_st = 0; upg_st < upg_streak_count; upg_st++)
                        {
                            var upg_sa = 188 + (upg_st mod 7) * 25 + sin(t * 360 + upg_st * 29) * 7;
                            var upg_sr = upg_radius * (0.42 + (upg_st mod 4) * 0.16);
                            var upg_sx = upg_cx + lengthdir_x(upg_sr, upg_sa);
                            var upg_sy = upg_cy + lengthdir_y(upg_sr * 0.68, upg_sa);
                            var upg_slen = 13 + (upg_st mod 3) * 7;
                            var upg_sdir = upg_sa + 165 + sin(t * 420 + upg_st * 13) * 8;
                            draw_set_alpha(alpha * (1 - upg_fade) * (0.38 + 0.12 * (upg_st mod 3)));
                            draw_set_color(upg_wind_cols[1 + (upg_st mod 3)]);
                            draw_line_width(upg_sx, upg_sy,
                                upg_sx + lengthdir_x(upg_slen, upg_sdir),
                                upg_sy + lengthdir_y(upg_slen * 0.55, upg_sdir), upg_level == 2 ? 1.15 : 1.45);
                        }
                    }

                    // 三级：在两道主刃身后加入更密集的风尘与羽状碎流，分布在整个命中区域。
                    if (upg_level >= 3)
                    {
                        for (var upg_wslash = 0; upg_wslash < 4; upg_wslash++)
                        {
                            var upg_wangle = upg_wslash * 45 + t * 95;
                            var upg_wlen = upg_radius * 1.28;
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.54);
                            draw_set_color(upg_wind_cols[1 + (upg_wslash mod 2)]);
                            draw_line_width(upg_cx + lengthdir_x(upg_wlen, upg_wangle),
                                upg_cy + lengthdir_y(upg_wlen * 0.55, upg_wangle),
                                upg_cx + lengthdir_x(upg_wlen, upg_wangle + 28),
                                upg_cy + lengthdir_y(upg_wlen * 0.55, upg_wangle + 28), 2.8);
                        }

                        for (var upg_wdust = 0; upg_wdust < 26; upg_wdust++)
                        {
                            var upg_da = upg_wdust * 137.5 + t * (upg_wdust mod 2 == 0 ? -210 : 175);
                            var upg_dr = upg_radius * (0.28 + (upg_wdust mod 6) * 0.105);
                            var upg_dx = upg_cx + lengthdir_x(upg_dr, upg_da);
                            var upg_dy = upg_cy + lengthdir_y(upg_dr * 0.64, upg_da);
                            var upg_drift = 5 + (upg_wdust mod 4) * 3;
                            draw_set_alpha(alpha * (1 - upg_fade) * (0.42 + 0.12 * (upg_wdust mod 3)));
                            draw_set_color(upg_wind_cols[1 + (upg_wdust mod 3)]);
                            draw_line_width(upg_dx, upg_dy,
                                upg_dx + lengthdir_x(upg_drift, upg_da + 90),
                                upg_dy + lengthdir_y(upg_drift * 0.55, upg_da + 90), 1.0 + (upg_wdust mod 2) * 0.45);
                        }

                        // 背景中的三组掠风弧只做速度方向提示，不形成更大的环。
                        for (var upg_wtrail = 0; upg_wtrail < 3; upg_wtrail++)
                        {
                            var upg_ta = 205 + upg_wtrail * 21 + t * 130;
                            var upg_tr = upg_radius * (0.74 + upg_wtrail * 0.09);
                            var upg_tx1 = upg_cx + lengthdir_x(upg_tr, upg_ta);
                            var upg_ty1 = upg_cy + lengthdir_y(upg_tr * 0.62, upg_ta);
                            var upg_tx2 = upg_cx + lengthdir_x(upg_tr * 0.76, upg_ta + 20);
                            var upg_ty2 = upg_cy + lengthdir_y(upg_tr * 0.48, upg_ta + 20);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.32);
                            draw_set_color(upg_wind_cols[2]);
                            draw_line_width(upg_tx1, upg_ty1, upg_tx2, upg_ty2, 1.3);
                        }
                    }
                }
                break;

                // 霜落：从普通冰枪进阶为多层冰晶坠击，三级形成大型六芒冰印。
                case 3:
                {
                    var upg_ice_cols = [make_color_rgb(45, 115, 205),
                        make_color_rgb(75, 175, 235), make_color_rgb(155, 220, 250),
                        make_color_rgb(220, 248, 255), make_color_rgb(255, 255, 255)];
                    for (var upg_ii = 0; upg_ii < upg_count; upg_ii++)
                    {
                        var upg_ia = upg_ii * (360 / upg_count) + t * (upg_level == 1 ? 65 : 105);
                        var upg_ir = upg_radius * (0.55 + 0.1 * sin(upg_ii * 2.4));
                        var upg_ix = upg_cx + lengthdir_x(upg_ir, upg_ia);
                        var upg_iy = upg_cy + lengthdir_y(upg_ir * 0.7, upg_ia);
                        var upg_isize = (8 + (upg_ii mod 3) * 3 + upg_level * 2) * upg_scale;
                        var upg_itip_x = upg_ix + lengthdir_x(upg_isize * 1.8, upg_ia + 90);
                        var upg_itip_y = upg_iy + lengthdir_y(upg_isize * 1.8, upg_ia + 90);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.82);
                        draw_set_color(upg_ice_cols[1 + (upg_ii mod 2)]);
                        draw_triangle(upg_itip_x, upg_itip_y,
                            upg_ix + lengthdir_x(upg_isize, upg_ia + 205),
                            upg_iy + lengthdir_y(upg_isize, upg_ia + 205),
                            upg_ix + lengthdir_x(upg_isize * 0.7, upg_ia + 330),
                            upg_iy + lengthdir_y(upg_isize * 0.7, upg_ia + 330), false);
                        draw_set_color(upg_ice_cols[3]);
                        draw_line_width(upg_ix, upg_iy, upg_itip_x, upg_itip_y, 1.7);
                        draw_set_color(c_white);
                        draw_circle(upg_itip_x, upg_itip_y, 1.6, false);
                    }
                    // 冰晶骨架：等级越高，分支越多、覆盖范围越大。
                    var upg_ibranches = 6 + upg_level * 2;
                    for (var upg_ib = 0; upg_ib < upg_ibranches; upg_ib++)
                    {
                        var upg_iba = upg_ib * (360 / upg_ibranches) - t * 48;
                        var upg_ibr = upg_radius * (upg_level >= 3 ? 1.55 : 1.12);
                        var upg_ibx = upg_cx + lengthdir_x(upg_ibr, upg_iba);
                        var upg_iby = upg_cy + lengthdir_y(upg_ibr * 0.68, upg_iba);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.6);
                        draw_set_color(upg_ice_cols[2]);
                        draw_line_width(upg_cx, upg_cy, upg_ibx, upg_iby, upg_level >= 2 ? 2.6 : 1.4);
                        draw_set_color(upg_ice_cols[4]);
                        draw_line_width(upg_cx + lengthdir_x(upg_ibr * 0.62, upg_iba),
                            upg_cy + lengthdir_y(upg_ibr * 0.42, upg_iba),
                            upg_cx + lengthdir_x(upg_ibr * 0.82, upg_iba + 5),
                            upg_cy + lengthdir_y(upg_ibr * 0.56, upg_iba + 5), 1.2);
                    }
                    // 二级起，命中区域内出现悬浮霜屑与斜向雪线；它们分布在冰晶之间，不附着在冰棱上。
                    if (upg_level >= 2)
                    {
                        var upg_frost_count = (upg_level == 2) ? 12 : 24;
                        for (var upg_fm = 0; upg_fm < upg_frost_count; upg_fm++)
                        {
                            var upg_fa2 = upg_fm * 137.5 - t * (upg_fm mod 2 == 0 ? 75 : 112);
                            var upg_fr2 = upg_radius * (0.25 + (upg_fm mod 6) * 0.115);
                            var upg_fmx = upg_cx + lengthdir_x(upg_fr2, upg_fa2);
                            var upg_fmy = upg_cy + lengthdir_y(upg_fr2 * 0.66, upg_fa2);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.58);
                            draw_set_color(upg_ice_cols[2 + (upg_fm mod 3)]);
                            draw_line_width(upg_fmx, upg_fmy,
                                upg_fmx + lengthdir_x(7 + (upg_fm mod 3) * 3, upg_fa2 + 90),
                                upg_fmy + lengthdir_y(4 + (upg_fm mod 3) * 2, upg_fa2 + 90), 0.9);
                        }
                    }
                    if (upg_level >= 3)
                    {
                        // 六边形冰印由断续晶脊构成，不画成单一圆环。
                        for (var upg_ih = 0; upg_ih < 6; upg_ih++)
                        {
                            var upg_ha = upg_ih * 60 + t * 28;
                            var upg_hx1 = upg_cx + lengthdir_x(upg_radius * 1.8, upg_ha);
                            var upg_hy1 = upg_cy + lengthdir_y(upg_radius * 1.25, upg_ha);
                            var upg_hx2 = upg_cx + lengthdir_x(upg_radius * 1.8, upg_ha + 48);
                            var upg_hy2 = upg_cy + lengthdir_y(upg_radius * 1.25, upg_ha + 48);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.68);
                            draw_set_color(upg_ice_cols[1 + (upg_ih mod 3)]);
                            draw_line_width(upg_hx1, upg_hy1, upg_hx2, upg_hy2, 3.2);
                            draw_set_color(c_white);
                            draw_line_width(upg_hx1, upg_hy1, upg_hx2, upg_hy2, 0.9);
                        }
                    }
                }
                break;

                // 岩盾：强化不是加黄色光罩，而是让地脉继续隆起，形成更厚的石质护壁。
                case 4:
                {
                    var upg_rock_cols = [make_color_rgb(65, 74, 75),
                        make_color_rgb(100, 111, 108), make_color_rgb(145, 150, 137),
                        make_color_rgb(190, 177, 145), make_color_rgb(221, 199, 153)];
                    var upg_rock_count = 4 + upg_level * 2;
                    for (var upg_ri = 0; upg_ri < upg_rock_count; upg_ri++)
                    {
                        var upg_ra = 195 + upg_ri * (150 / max(1, upg_rock_count - 1))
                            + sin(t * 12 + upg_ri) * 5;
                        var upg_rr = upg_radius * (0.72 + 0.13 * (upg_ri mod 3));
                        var upg_rx = upg_cx + lengthdir_x(upg_rr, upg_ra);
                        var upg_ry = upg_cy + lengthdir_y(upg_rr * 0.48, upg_ra);
                        var upg_rh = (23 + (upg_ri mod 3) * 11 + upg_level * 7) * upg_scale;
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.9);
                        draw_set_color(upg_rock_cols[0]);
                        draw_triangle(upg_rx - upg_rh * 0.7, upg_ry + upg_rh,
                            upg_rx - 4, upg_ry - upg_rh,
                            upg_rx + upg_rh * 0.8, upg_ry + upg_rh * 0.6, false);
                        draw_set_color(upg_rock_cols[1 + (upg_ri mod 2)]);
                        draw_triangle(upg_rx - 4, upg_ry - upg_rh,
                            upg_rx + upg_rh * 0.8, upg_ry + upg_rh * 0.6,
                            upg_rx + 2, upg_ry + upg_rh * 0.9, false);
                        draw_set_color(upg_rock_cols[3]);
                        draw_line_width(upg_rx - 3, upg_ry - upg_rh + 5,
                            upg_rx + upg_rh * 0.42, upg_ry + upg_rh * 0.22, 2.2);
                        draw_set_color(upg_rock_cols[4]);
                        draw_line_width(upg_rx - 1, upg_ry - upg_rh + 7,
                            upg_rx + upg_rh * 0.25, upg_ry + upg_rh * 0.08, 0.9);
                    }
                    // 地面裂纹逐层向外延伸，三级以上形成完整的断裂地脉。
                    for (var upg_rc = 0; upg_rc < 8 + upg_level * 3; upg_rc++)
                    {
                        var upg_ca = upg_rc * (360 / (8 + upg_level * 3)) + t * 22;
                        var upg_cr = upg_radius * (0.45 + 0.72 * upg_power);
                        var upg_cx2 = upg_cx + lengthdir_x(upg_cr, upg_ca);
                        var upg_cy2 = upg_cy + lengthdir_y(upg_cr * 0.36, upg_ca);
                        var upg_cx3 = upg_cx2 + lengthdir_x(14 + upg_level * 5, upg_ca + 28);
                        var upg_cy3 = upg_cy2 + lengthdir_y(8 + upg_level * 3, upg_ca + 28);
                        draw_set_alpha(alpha * (1 - upg_fade) * 0.78);
                        draw_set_color(upg_rock_cols[2]);
                        draw_line_width(upg_cx, upg_cy + 40, upg_cx2, upg_cy2 + 40, 2.4);
                        draw_set_color(upg_rock_cols[4]);
                        draw_line_width(upg_cx2, upg_cy2 + 40, upg_cx3, upg_cy3 + 40, 1.2);
                    }
                    // 二级起在石壁周围加入飞散的细碎尘土；三级增加掠过画面的砂砾轨迹。
                    if (upg_level >= 2)
                    {
                        var upg_dust_count = (upg_level == 2) ? 12 : 25;
                        for (var upg_rd = 0; upg_rd < upg_dust_count; upg_rd++)
                        {
                            var upg_da2 = upg_rd * 137.5 + t * (upg_rd mod 2 == 0 ? 62 : -84);
                            var upg_rr2 = upg_radius * (0.38 + (upg_rd mod 5) * 0.12);
                            var upg_rdx = upg_cx + lengthdir_x(upg_rr2, upg_da2);
                            var upg_rdy = upg_cy + lengthdir_y(upg_rr2 * 0.42, upg_da2) + 28;
                            var upg_rdl = 3 + (upg_rd mod 4) * 2;
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.48);
                            draw_set_color(upg_rock_cols[1 + (upg_rd mod 3)]);
                            draw_line_width(upg_rdx, upg_rdy,
                                upg_rdx + lengthdir_x(upg_rdl, upg_da2 + 25),
                                upg_rdy + lengthdir_y(upg_rdl * 0.5, upg_da2 + 25), 1.0);
                        }
                    }
                    // 强化岩盾采用真正的两层生长：底排先从地面顶出，随后上排从底排顶缘继续生长。
                    // 两排错开接缝，形成连续的垒石结构，而不是在角色腰间凭空多出尖石。
                    var upg_wall_ground = upg_cy + 174;
                    var upg_base_rise = clamp((t - 0.08) / 0.30, 0, 1);
                    var upg_upper_rise = clamp((t - (upg_level >= 2 ? 0.34 : 0.52)) / 0.26, 0, 1);
                    var upg_wall_cols = [make_color_rgb(69,78,77), make_color_rgb(105,114,108),
                        make_color_rgb(145,150,137), make_color_rgb(190,181,153)];
                    var upg_wall_panels = (upg_level == 1) ? 5 : (upg_level == 2 ? 7 : 9);
                    for (var upg_row = 0; upg_row < (upg_level >= 2 ? 2 : 1); upg_row++)
                    {
                        var upg_row_rise = (upg_row == 0) ? upg_base_rise : upg_upper_rise;
                        var upg_row_h = (upg_row == 0) ? 62 : 54;
                        var upg_row_base = upg_wall_ground - (upg_row == 0 ? 0 : 62);
                        for (var upg_panel = 0; upg_panel < upg_wall_panels; upg_panel++)
                        {
                            var upg_px2 = upg_cx + (upg_panel - (upg_wall_panels - 1) * 0.5) * 25;
                            var upg_pw2 = 15 + (upg_panel mod 3) * 3;
                            var upg_peak2 = upg_row_base - upg_row_h * upg_row_rise
                                - (upg_panel mod 2) * 8 * upg_row_rise;
                            var upg_bottom2 = upg_row_base + 3;
                            var upg_peakx2 = upg_px2 + ((upg_panel mod 2 == 0) ? -5 : 6);
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.92);
                            draw_set_color(upg_wall_cols[0]);
                            draw_triangle(upg_px2 - upg_pw2, upg_bottom2,
                                upg_peakx2, upg_peak2,
                                upg_px2 + upg_pw2, upg_bottom2, false);
                            draw_set_color(upg_wall_cols[1 + (upg_panel mod 2)]);
                            draw_triangle(upg_px2 - upg_pw2 + 3, upg_bottom2 - 3,
                                upg_peakx2, upg_peak2 + 5,
                                upg_px2 + 2, upg_bottom2 - 15, false);
                            draw_set_color(upg_wall_cols[3]);
                            draw_line_width(upg_peakx2, upg_peak2 + 5,
                                upg_px2 - 2, upg_bottom2 - 20, 1.5);
                            // 石块之间留出深色接缝，强化层次和砌垒感。
                            draw_set_color(make_color_rgb(55,62,61));
                            draw_line_width(upg_px2 + upg_pw2 - 2, upg_bottom2 - 3,
                                upg_px2 + upg_pw2 - 1, upg_peak2 + 13, 1.4);
                        }
                    }
                    if (upg_level >= 3)
                    {
                        // 最高阶在两侧再立起高耸岩脊，形成明显的防御升级轮廓。
                        for (var upg_rp = 0; upg_rp < 2; upg_rp++)
                        {
                            var upg_side = (upg_rp == 0) ? -1 : 1;
                            var upg_px = upg_cx + upg_side * upg_radius * 1.42;
                            var upg_py = upg_cy + 26;
                            draw_set_alpha(alpha * (1 - upg_fade) * 0.92);
                            draw_set_color(upg_rock_cols[0]);
                            draw_triangle(upg_px - 27, upg_py + 70,
                                upg_px + upg_side * 8, upg_py - 82,
                                upg_px + 34, upg_py + 70, false);
                            draw_set_color(upg_rock_cols[2]);
                            draw_triangle(upg_px - 13, upg_py + 58,
                                upg_px + upg_side * 8, upg_py - 66,
                                upg_px + 19, upg_py + 34, false);
                            draw_set_color(upg_rock_cols[4]);
                            draw_line_width(upg_px + upg_side * 8, upg_py - 65,
                                upg_px + 14, upg_py + 20, 2.2);
                        }
                    }
                }
                break;
            }

            gpu_set_blendmode(0);
            draw_set_alpha(1);
        }
        break;

        case "fireball":
        {
            // 加法混合模式 = 真正发光（多层火焰叠加会变得非常亮）
            gpu_set_blendmode(1);

            var fire_dir = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
            var fire_side = fire_dir + 90;
            var fire_pulse = 0.88 + 0.12 * sin(t * 28);

            // 多层尾焰：宽阔的热浪底色、橙红火舌与白金色核心。
            for (var flame_i = 5; flame_i >= 1; flame_i--)
            {
                var flame_p = flame_i / 5;
                var tail_dist = flame_i * 31 * travel_ease;
                var tail_x = px + lengthdir_x(tail_dist, fire_dir + 180);
                var tail_y = py + lengthdir_y(tail_dist, fire_dir + 180);
                var tail_wobble = sin(t * 24 - flame_i * 1.7) * (4 + flame_i * 2);
                tail_x += lengthdir_x(tail_wobble, fire_side);
                tail_y += lengthdir_y(tail_wobble, fire_side);

                draw_set_alpha(alpha * (0.12 + 0.11 * (6 - flame_i)));
                draw_set_color(make_color_rgb(255, 45, 8));
                draw_circle(tail_x, tail_y, 10 + (6 - flame_i) * 4, false);
                draw_set_alpha(alpha * 0.82);
                draw_set_color(make_color_rgb(255, 125, 20));
                draw_circle(tail_x, tail_y, 6 + (6 - flame_i) * 2, false);
                draw_set_color(make_color_rgb(255, 220, 95));
                draw_circle(tail_x, tail_y, 3 + (6 - flame_i), false);
            }

            // 火球外层热焰与内部熔融核心。
            draw_set_alpha(alpha * 0.3);
            draw_set_color(make_color_rgb(255, 65, 10));
            draw_circle(px, py, 53 * fire_pulse, false);
            draw_set_alpha(alpha);
            draw_set_color(make_color_rgb(245, 55, 12));
            draw_circle(px, py, 38 * fire_pulse, false);
            draw_set_color(make_color_rgb(255, 125, 22));
            draw_circle(px, py, 29 * fire_pulse, false);
            draw_set_color(make_color_rgb(255, 205, 70));
            draw_circle(px - 4, py - 5, 19 * fire_pulse, false);
            draw_set_color(make_color_rgb(255, 250, 205));
            draw_circle(px - 8, py - 9, 9, false);

            // 不规则火舌沿球体边缘跳动。
            for (var fire_tongue = 0; fire_tongue < 9; fire_tongue++)
            {
                var tongue_a = fire_tongue * 40 + t * 115;
                var tongue_len = 45 + 12 * sin(t * 25 + fire_tongue * 2.1);
                var tongue_x1 = px + lengthdir_x(25, tongue_a);
                var tongue_y1 = py + lengthdir_y(25, tongue_a);
                var tongue_x2 = px + lengthdir_x(tongue_len, tongue_a + 8 * sin(t * 18 + fire_tongue));
                var tongue_y2 = py + lengthdir_y(tongue_len, tongue_a + 8 * sin(t * 18 + fire_tongue));
                draw_set_alpha(alpha * 0.85);
                draw_set_color(make_color_rgb(255, 105, 18));
                draw_line_width(tongue_x1, tongue_y1, tongue_x2, tongue_y2, 7);
                draw_set_color(make_color_rgb(255, 220, 110));
                draw_line_width(tongue_x1, tongue_y1, tongue_x2, tongue_y2, 2);
            }

            // 命中：外扩冲击环、放射火星与短暂白热闪光。
            if (t > 0.68)
            {
                var hit = clamp((t - 0.68) / 0.32, 0, 1);
                draw_set_alpha(alpha * (1 - hit * 0.35));
                draw_set_color(make_color_rgb(255, 65, 12));
                draw_circle(fx.tx, fx.ty, 34 + hit * 88, true);
                draw_set_color(make_color_rgb(255, 175, 45));
                draw_circle(fx.tx, fx.ty, 19 + hit * 54, true);
                draw_set_color(c_white);
                draw_circle(fx.tx, fx.ty, 8 + hit * 15, true);
                for (var fire_ray = 0; fire_ray < 12; fire_ray++)
                {
                    var ray_dir = fire_ray * 30 + t * 65;
                    var ray_len = 38 + hit * 76 + 9 * sin(t * 20 + fire_ray);
                    draw_set_color(make_color_rgb(255, 100, 20));
                    draw_line_width(
                        fx.tx + lengthdir_x(12, ray_dir), fx.ty + lengthdir_y(12, ray_dir),
                        fx.tx + lengthdir_x(ray_len, ray_dir), fx.ty + lengthdir_y(ray_len, ray_dir), 6);
                    draw_set_color(make_color_rgb(255, 225, 135));
                    draw_line_width(
                        fx.tx + lengthdir_x(16, ray_dir), fx.ty + lengthdir_y(16, ray_dir),
                        fx.tx + lengthdir_x(ray_len * 0.72, ray_dir), fx.ty + lengthdir_y(ray_len * 0.72, ray_dir), 2);
                }
            }
            // 火球结束，恢复正常混合模式
            gpu_set_blendmode(0);
        }
        break;


        case "wind_blade":
        {
            // 风刃也用加法混合，让风的能量感更强
            gpu_set_blendmode(1);
            var slash_dir = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
            var first_phase = clamp((t - 0.08) / 0.36, 0, 1);
            if (first_phase > 0 && first_phase < 1)
            {
                var slash_x = lerp(fx.sx, fx.tx, first_phase);
                var slash_y = lerp(fx.sy, fx.ty, first_phase);
                var slash_angle = slash_dir + 28;

                // 用多段采样绘制弧形风刃，中央鼓起、两端收尖。
                var arc_prev_x = 0;
                var arc_prev_y = 0;
                var arc_inner_prev_x = 0;
                var arc_inner_prev_y = 0;
                for (var arc_i = 0; arc_i <= 16; arc_i++)
                {
                    var arc_u = arc_i / 16;
                    var arc_side = (arc_u - 0.5) * 2;
                    var arc_forward = (1 - arc_side * arc_side) * 25;
                    var arc_width = sin(arc_u * 3.14159265) * 1;
                    var arc_x = slash_x + lengthdir_x(112 * arc_side, slash_angle + 90)
                        + lengthdir_x(arc_forward, slash_angle);
                    var arc_y = slash_y + lengthdir_y(112 * arc_side, slash_angle + 90)
                        + lengthdir_y(arc_forward, slash_angle);
                    if (arc_i > 0)
                    {
                        draw_set_alpha(alpha * (1 - first_phase * 0.25));
                        draw_set_color(make_color_rgb(45, 205, 235));
                        draw_line_width(arc_prev_x, arc_prev_y, arc_x, arc_y, 16 * sin(arc_u * 3.14159265) + 2);
                        draw_set_color(make_color_rgb(210, 255, 255));
                        draw_line_width(arc_inner_prev_x, arc_inner_prev_y, arc_x, arc_y, 4 * sin(arc_u * 3.14159265) + 1);
                    }
                    arc_prev_x = arc_x;
                    arc_prev_y = arc_y;
                    arc_inner_prev_x = arc_x - lengthdir_x(4, slash_angle);
                    arc_inner_prev_y = arc_y - lengthdir_y(4, slash_angle);
                }

                // 弧线外围的细风丝与尾端旋涡。
                for (var wind_thread = 0; wind_thread < 3; wind_thread++)
                {
                    var thread_u = 0.16 + wind_thread * 0.29;
                    var thread_side = (thread_u - 0.5) * 2;
                    var thread_x = slash_x + lengthdir_x(112 * thread_side, slash_angle + 90)
                        + lengthdir_x(25 * (1 - thread_side * thread_side), slash_angle);
                    var thread_y = slash_y + lengthdir_y(112 * thread_side, slash_angle + 90)
                        + lengthdir_y(25 * (1 - thread_side * thread_side), slash_angle);
                    draw_set_alpha(alpha * 0.65);
                    draw_set_color(make_color_rgb(135, 250, 255));
                    draw_circle(thread_x, thread_y, 4 + 3 * sin(t * 24 + wind_thread), false);
                }
            }

            var second_phase = clamp((t - 0.54) / 0.38, 0, 1);
            if (second_phase > 0)
            {
                var second_x = lerp(fx.sx, fx.tx, second_phase);
                var second_y = lerp(fx.sy, fx.ty, second_phase);
                var second_angle = slash_dir - 24;
                var second_prev_x = 0;
                var second_prev_y = 0;
                for (var second_arc_i = 0; second_arc_i <= 16; second_arc_i++)
                {
                    var second_u = second_arc_i / 16;
                    var second_side = (second_u - 0.5) * 2;
                    var second_bow = (1 - second_side * second_side) * 32;
                    var second_arc_x = second_x + lengthdir_x(136 * second_side, second_angle + 90)
                        + lengthdir_x(second_bow, second_angle);
                    var second_arc_y = second_y + lengthdir_y(136 * second_side, second_angle + 90)
                        + lengthdir_y(second_bow, second_angle);
                    if (second_arc_i > 0)
                    {
                        draw_set_alpha(alpha * (1 - second_phase * 0.2));
                        draw_set_color(make_color_rgb(125, 235, 255));
                        draw_line_width(second_prev_x, second_prev_y, second_arc_x, second_arc_y, 12 * sin(second_u * 3.14159265) + 2);
                        draw_set_color(c_white);
                        draw_line_width(second_prev_x, second_prev_y, second_arc_x, second_arc_y, 3 * sin(second_u * 3.14159265) + 1);
                    }
                    second_prev_x = second_arc_x;
                    second_prev_y = second_arc_y;
                }
            }
            // 风刃结束，恢复正常混合模式
            gpu_set_blendmode(0);
        }
        break;


        case "frost_fall":
        {
            // 霜落：不扩大主体尺寸，而是在原有冰棱轮廓内增加晶面、折射层与细密冰纹。
            var ff_hit_phase = clamp((t - 0.72) / 0.28, 0, 1);
            if (t < 0.72)
            {
                var ff_ang = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
                var ff_len = 142;
                var ff_perp = ff_ang + 90;
                var ff_tip_x = px + lengthdir_x(ff_len, ff_ang);
                var ff_tip_y = py + lengthdir_y(ff_len, ff_ang);
                var ff_tail_x = px - lengthdir_x(ff_len * 0.66, ff_ang);
                var ff_tail_y = py - lengthdir_y(ff_len * 0.66, ff_ang);
                var ff_w = 25;
                var ff_lx = px + lengthdir_x(ff_w, ff_perp);
                var ff_ly = py + lengthdir_y(ff_w, ff_perp);
                var ff_rx = px - lengthdir_x(ff_w, ff_perp);
                var ff_ry = py - lengthdir_y(ff_w, ff_perp);

                // 极淡的折射边缘只贴着晶体，不增加外部光柱的宽度。
                draw_set_alpha(alpha * 0.10);
                draw_set_color(make_color_rgb(105, 205, 250));
                draw_line_width(ff_tail_x, ff_tail_y, ff_tip_x, ff_tip_y, 29);

                // 冰晶主体的左右主切面。
                draw_set_alpha(alpha * 0.96);
                draw_set_color(make_color_rgb(43, 119, 190));
                draw_triangle(ff_tip_x, ff_tip_y, ff_lx, ff_ly, ff_tail_x, ff_tail_y, false);
                draw_set_color(make_color_rgb(103, 184, 226));
                draw_triangle(ff_tip_x, ff_tip_y, ff_tail_x, ff_tail_y, ff_rx, ff_ry, false);

                // 主体内部拆出不对称的次级晶面：每块面共享原轮廓，不产生额外碎片。
                var ff_mid_x = px - lengthdir_x(43, ff_ang);
                var ff_mid_y = py - lengthdir_y(43, ff_ang);
                var ff_facet_lx = px + lengthdir_x(13, ff_perp) - lengthdir_x(26, ff_ang);
                var ff_facet_ly = py + lengthdir_y(13, ff_perp) - lengthdir_y(26, ff_ang);
                var ff_facet_rx = px - lengthdir_x(9, ff_perp) - lengthdir_x(59, ff_ang);
                var ff_facet_ry = py - lengthdir_y(9, ff_perp) - lengthdir_y(59, ff_ang);
                draw_set_color(make_color_rgb(174, 224, 246));
                draw_triangle(ff_tip_x, ff_tip_y, ff_facet_lx, ff_facet_ly, ff_mid_x, ff_mid_y, false);
                draw_set_color(make_color_rgb(74, 151, 207));
                draw_triangle(ff_tip_x, ff_tip_y, ff_mid_x, ff_mid_y, ff_facet_rx, ff_facet_ry, false);
                draw_set_color(make_color_rgb(220, 246, 255));
                draw_triangle(ff_tip_x, ff_tip_y,
                    px + lengthdir_x(5, ff_perp) - lengthdir_x(24, ff_ang),
                    py + lengthdir_y(5, ff_perp) - lengthdir_y(24, ff_ang),
                    px - lengthdir_x(3, ff_perp) - lengthdir_x(73, ff_ang),
                    py - lengthdir_y(3, ff_perp) - lengthdir_y(73, ff_ang), false);

                // 晶脊、切面交界与短折射纹。线条落在晶体内部，细节密度增加但轮廓不变。
                draw_set_color(c_white);
                draw_line_width(px + lengthdir_x(8, ff_perp), py + lengthdir_y(8, ff_perp),
                    ff_tip_x, ff_tip_y, 2.1);
                draw_set_color(make_color_rgb(139, 214, 246));
                draw_line_width(ff_tail_x + lengthdir_x(18, ff_perp), ff_tail_y + lengthdir_y(18, ff_perp),
                    px + lengthdir_x(18, ff_perp) - lengthdir_x(28, ff_ang),
                    py + lengthdir_y(18, ff_perp) - lengthdir_y(28, ff_ang), 1.35);
                draw_line_width(px - lengthdir_x(14, ff_perp) - lengthdir_x(17, ff_ang),
                    py - lengthdir_y(14, ff_perp) - lengthdir_y(17, ff_ang),
                    ff_tip_x - lengthdir_x(25, ff_ang), ff_tip_y - lengthdir_y(25, ff_ang), 1.2);
                draw_set_color(make_color_rgb(238, 252, 255));
                draw_line_width(ff_mid_x, ff_mid_y,
                    ff_mid_x + lengthdir_x(19, ff_perp) - lengthdir_x(12, ff_ang),
                    ff_mid_y + lengthdir_y(19, ff_perp) - lengthdir_y(12, ff_ang), 1.0);
                draw_line_width(ff_mid_x, ff_mid_y,
                    ff_mid_x - lengthdir_x(13, ff_perp) - lengthdir_x(21, ff_ang),
                    ff_mid_y - lengthdir_y(13, ff_perp) - lengthdir_y(21, ff_ang), 0.85);

                // 尾部内部的细长冰纹，避免整块晶体显得像纯色三角形。
                for (var ff_vein = 0; ff_vein < 3; ff_vein++)
                {
                    var ff_vu = 0.28 + ff_vein * 0.17;
                    var ff_vx = lerp(px, ff_tail_x, ff_vu);
                    var ff_vy = lerp(py, ff_tail_y, ff_vu);
                    var ff_vside = (ff_vein - 1) * 5;
                    draw_set_alpha(alpha * (0.55 + ff_vein * 0.08));
                    draw_set_color(ff_vein == 1 ? c_white : make_color_rgb(164, 225, 249));
                    draw_line_width(
                        ff_vx + lengthdir_x(ff_vside, ff_perp),
                        ff_vy + lengthdir_y(ff_vside, ff_perp),
                        ff_vx + lengthdir_x(ff_vside + 7, ff_perp) - lengthdir_x(13, ff_ang),
                        ff_vy + lengthdir_y(ff_vside + 7, ff_perp) - lengthdir_y(13, ff_ang),
                        0.8);
                }

                // 尖端前方两道窄霜痕，仍限制在原有视觉范围内。
                for (var ff_wake = 0; ff_wake < 2; ff_wake++)
                {
                    var ff_wo = 18 + ff_wake * 13;
                    draw_set_alpha(alpha * (0.38 - ff_wake * 0.10));
                    draw_set_color(ff_wake == 0 ? make_color_rgb(220,248,255) : make_color_rgb(105,195,235));
                    draw_line_width(
                        ff_tip_x - lengthdir_x(ff_wo, ff_perp) - lengthdir_x(18, ff_ang),
                        ff_tip_y - lengthdir_y(ff_wo, ff_perp) - lengthdir_y(18, ff_ang),
                        ff_tip_x + lengthdir_x(ff_wo, ff_perp) - lengthdir_x(18, ff_ang),
                        ff_tip_y + lengthdir_y(ff_wo, ff_perp) - lengthdir_y(18, ff_ang),
                        ff_wake == 0 ? 1.8 : 1.0);
                }
            }
            else
            {
                // 命中区域保持原尺寸，细节集中在冰层内部的层理与裂隙结构。
                var ff_p = ff_hit_phase;
                var ff_flash = 1 - clamp(ff_p * 2.4, 0, 1);
                draw_set_alpha(alpha * ff_flash * 0.68);
                draw_set_color(make_color_rgb(220,248,255));
                draw_circle(fx.tx, fx.ty, 7 + ff_p * 17, true);

                // 不规则主裂隙：每条裂纹分段转折，部分节点出现二级分叉。
                var ff_dirs = [-164,-111,-48,13,72,139];
                var ff_lengths = [74,112,88,126,68,101];
                for (var ff_crack = 0; ff_crack < 6; ff_crack++)
                {
                    var ff_a = ff_dirs[ff_crack] + sin(ff_p * 90 + ff_crack * 37) * 3;
                    var ff_l = ff_lengths[ff_crack] * (0.35 + ff_p * 0.65);
                    var ff_bend = (ff_crack mod 2 == 0) ? 9 : -11;
                    var ff_x1 = fx.tx + lengthdir_x(8, ff_a);
                    var ff_y1 = fx.ty + lengthdir_y(8, ff_a);
                    var ff_x2 = fx.tx + lengthdir_x(ff_l * 0.56, ff_a) + lengthdir_x(ff_bend, ff_a + 90);
                    var ff_y2 = fx.ty + lengthdir_y(ff_l * 0.56, ff_a) + lengthdir_y(ff_bend, ff_a + 90);
                    var ff_x3 = fx.tx + lengthdir_x(ff_l, ff_a) + lengthdir_x(ff_bend * 0.45, ff_a + 90);
                    var ff_y3 = fx.ty + lengthdir_y(ff_l, ff_a) + lengthdir_y(ff_bend * 0.45, ff_a + 90);
                    draw_set_alpha(alpha * (1 - ff_p * 0.42));
                    draw_set_color(make_color_rgb(83,171,218));
                    draw_line_width(ff_x1, ff_y1, ff_x2, ff_y2, 2.3);
                    draw_line_width(ff_x2, ff_y2, ff_x3, ff_y3, 1.45);
                    draw_set_color(make_color_rgb(218,247,255));
                    draw_line_width(ff_x1, ff_y1, ff_x2, ff_y2, 0.75);

                    if (ff_crack == 0 || ff_crack == 2 || ff_crack == 4)
                    {
                        var ff_branch_a = ff_a + ((ff_crack == 2) ? -31 : 34);
                        var ff_branch_len = (ff_crack == 2 ? 23 : 17) * ff_p;
                        var ff_bx = lerp(ff_x2, ff_x3, 0.32);
                        var ff_by = lerp(ff_y2, ff_y3, 0.32);
                        draw_set_alpha(alpha * (1 - ff_p * 0.5) * 0.76);
                        draw_set_color(make_color_rgb(151,215,242));
                        draw_line_width(ff_bx, ff_by,
                            ff_bx + lengthdir_x(ff_branch_len, ff_branch_a),
                            ff_by + lengthdir_y(ff_branch_len, ff_branch_a), 1.15);
                        // 分叉末端再出现一条极短的冰脉，增加自然断裂的层次。
                        draw_set_alpha(alpha * (1 - ff_p) * 0.55);
                        draw_line_width(
                            ff_bx + lengthdir_x(ff_branch_len * 0.58, ff_branch_a),
                            ff_by + lengthdir_y(ff_branch_len * 0.58, ff_branch_a),
                            ff_bx + lengthdir_x(ff_branch_len * 0.58, ff_branch_a)
                                + lengthdir_x(8 * ff_p, ff_branch_a + 48),
                            ff_by + lengthdir_y(ff_branch_len * 0.58, ff_branch_a)
                                + lengthdir_y(8 * ff_p, ff_branch_a + 48), 0.8);
                    }
                }

                // 冰层的薄片切面：贴地、低矮，形状不对称，边缘有细亮的折射线。
                var ff_plate_a = [-153,-83,-12,61,151];
                var ff_plate_r = [22,31,25,35,24];
                for (var ff_plate = 0; ff_plate < 5; ff_plate++)
                {
                    var ff_pa = ff_plate_a[ff_plate];
                    var ff_pr = ff_plate_r[ff_plate] * (0.88 + ff_p * 0.12);
                    var ff_side_a = ff_pa + 90 + (ff_plate mod 2 == 0 ? 13 : -17);
                    var ff_bx = fx.tx + lengthdir_x(5, ff_pa);
                    var ff_by = fx.ty + lengthdir_y(5, ff_pa);
                    var ff_tipx = fx.tx + lengthdir_x(ff_pr, ff_pa);
                    var ff_tipy = fx.ty + lengthdir_y(ff_pr * 0.56, ff_pa);
                    var ff_cx = fx.tx + lengthdir_x(ff_pr * 0.42, ff_side_a);
                    var ff_cy = fx.ty + lengthdir_y(ff_pr * 0.28, ff_side_a);
                    draw_set_alpha(alpha * (1 - ff_p * 0.48));
                    draw_set_color(ff_plate mod 2 == 0 ? make_color_rgb(94,177,219) : make_color_rgb(143,208,236));
                    draw_triangle(ff_bx, ff_by, ff_tipx, ff_tipy, ff_cx, ff_cy, false);
                    draw_set_color(make_color_rgb(226,248,255));
                    draw_line_width(ff_bx, ff_by, ff_tipx, ff_tipy, 1.0);
                    draw_set_color(make_color_rgb(177,226,247));
                    draw_line_width(ff_tipx, ff_tipy, ff_cx, ff_cy, 0.75);
                }

                // 中心保留三片原尺寸冰晶，但补出主脊、侧面与内部反光。
                var ff_bloom = 1 + ff_p * 0.22;
                for (var ff_pet = 0; ff_pet < 3; ff_pet++)
                {
                    var ff_pa2 = ff_pet * 120 - 22;
                    var ff_pl = 24 + ff_pet * 8;
                    var ff_base_x = fx.tx + lengthdir_x(5, ff_pa2);
                    var ff_base_y = fx.ty + lengthdir_y(5, ff_pa2);
                    var ff_tip2_x = fx.tx + lengthdir_x(ff_pl * ff_bloom, ff_pa2);
                    var ff_tip2_y = fx.ty + lengthdir_y(ff_pl * ff_bloom, ff_pa2);
                    var ff_side_x = fx.tx + lengthdir_x(10, ff_pa2 + 90);
                    var ff_side_y = fx.ty + lengthdir_y(10, ff_pa2 + 90);
                    var ff_back_x = fx.tx + lengthdir_x(9, ff_pa2 - 90);
                    var ff_back_y = fx.ty + lengthdir_y(9, ff_pa2 - 90);
                    draw_set_alpha(alpha * (1 - ff_p * 0.5));
                    draw_set_color(make_color_rgb(81,158,211));
                    draw_triangle(ff_base_x, ff_base_y, ff_tip2_x, ff_tip2_y, ff_side_x, ff_side_y, false);
                    draw_set_color(make_color_rgb(174,222,245));
                    draw_triangle(ff_base_x, ff_base_y, ff_back_x, ff_back_y, ff_tip2_x, ff_tip2_y, false);
                    draw_set_color(make_color_rgb(235,251,255));
                    draw_line_width(ff_base_x, ff_base_y, ff_tip2_x, ff_tip2_y, 1.45);
                    draw_set_color(make_color_rgb(198,237,252));
                    draw_line_width(ff_base_x, ff_base_y,
                        ff_base_x + lengthdir_x(ff_pl * 0.48, ff_pa2 + 90),
                        ff_base_y + lengthdir_y(ff_pl * 0.27, ff_pa2 + 90), 0.8);
                }
            }
        }
        break;

        case "ignite":
        {
            // 引燃：细长火舌沿施法方向掠出，命中后在目标周围绽开火焰花冠。
            var ignite_dir = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
            var ignite_perp = ignite_dir + 90;
            var ignite_travel = clamp(t / 0.68, 0, 1);
            var ignite_ease = ignite_travel * ignite_travel * (3 - 2 * ignite_travel);
            var ignite_head_x = lerp(fx.sx, fx.tx, ignite_ease);
            var ignite_head_y = lerp(fx.sy, fx.ty, ignite_ease);

            // 火焰轨迹由分段弯曲的焰芯构成，不再是一整条直线光束。
            for (var ignite_seg = 0; ignite_seg < 11; ignite_seg++)
            {
                var seg_a = ignite_seg / 11;
                var seg_b = (ignite_seg + 1) / 11;
                var seg_wave_a = sin(seg_a * 10 + t * 15) * 13 * (1 - seg_a);
                var seg_wave_b = sin(seg_b * 10 + t * 15) * 13 * (1 - seg_b);
                var seg_ax = lerp(fx.sx, ignite_head_x, seg_a)
                    + lengthdir_x(seg_wave_a, ignite_perp);
                var seg_ay = lerp(fx.sy, ignite_head_y, seg_a)
                    + lengthdir_y(seg_wave_a, ignite_perp);
                var seg_bx = lerp(fx.sx, ignite_head_x, seg_b)
                    + lengthdir_x(seg_wave_b, ignite_perp);
                var seg_by = lerp(fx.sy, ignite_head_y, seg_b)
                    + lengthdir_y(seg_wave_b, ignite_perp);
                var seg_width = 12 * (1 - seg_a * 0.62);
                draw_set_alpha(alpha * 0.28);
                draw_set_color(make_color_rgb(255, 65, 12));
                draw_line_width(seg_ax, seg_ay, seg_bx, seg_by, seg_width + 13);
                draw_set_alpha(alpha * (1 - seg_a * 0.42));
                draw_set_color(make_color_rgb(255, 125, 25));
                draw_line_width(seg_ax, seg_ay, seg_bx, seg_by, seg_width);
                draw_set_color(make_color_rgb(255, 225, 135));
                draw_line_width(seg_ax, seg_ay, seg_bx, seg_by, max(2, seg_width * 0.24));
            }

            // 两道细焰丝贴着主焰流动，彼此错开，形成火焰内部的层次。
            for (var ignite_ribbon = 0; ignite_ribbon < 2; ignite_ribbon++)
            {
                var ribbon_side = (ignite_ribbon == 0) ? -1 : 1;
                for (var ribbon_seg = 0; ribbon_seg < 8; ribbon_seg++)
                {
                    var ribbon_a = ribbon_seg / 8;
                    var ribbon_b = (ribbon_seg + 1) / 8;
                    var ribbon_offset_a = ribbon_side * (9 + sin(ribbon_a * 13 + t * 12) * 5) * (1 - ribbon_a * 0.45);
                    var ribbon_offset_b = ribbon_side * (9 + sin(ribbon_b * 13 + t * 12) * 5) * (1 - ribbon_b * 0.45);
                    var ribbon_ax = lerp(fx.sx, ignite_head_x, ribbon_a) + lengthdir_x(ribbon_offset_a, ignite_perp);
                    var ribbon_ay = lerp(fx.sy, ignite_head_y, ribbon_a) + lengthdir_y(ribbon_offset_a, ignite_perp);
                    var ribbon_bx = lerp(fx.sx, ignite_head_x, ribbon_b) + lengthdir_x(ribbon_offset_b, ignite_perp);
                    var ribbon_by = lerp(fx.sy, ignite_head_y, ribbon_b) + lengthdir_y(ribbon_offset_b, ignite_perp);
                    draw_set_alpha(alpha * (0.62 - ribbon_a * 0.35));
                    draw_set_color(ignite_ribbon == 0
                        ? make_color_rgb(255, 185, 65) : make_color_rgb(255, 95, 22));
                    draw_line_width(ribbon_ax, ribbon_ay, ribbon_bx, ribbon_by, 2.5);
                }
            }

            // 焰头呈现尖锐的火舌形态，前端亮、尾部收束。
            var ignite_tip_len = 38;
            var ignite_tip_x = ignite_head_x + lengthdir_x(ignite_tip_len, ignite_dir);
            var ignite_tip_y = ignite_head_y + lengthdir_y(ignite_tip_len, ignite_dir);
            var ignite_wing_lx = ignite_head_x + lengthdir_x(15, ignite_dir + 90);
            var ignite_wing_ly = ignite_head_y + lengthdir_y(15, ignite_dir + 90);
            var ignite_wing_rx = ignite_head_x + lengthdir_x(15, ignite_dir - 90);
            var ignite_wing_ry = ignite_head_y + lengthdir_y(15, ignite_dir - 90);
            draw_set_alpha(alpha);
            draw_set_color(make_color_rgb(255, 105, 20));
            draw_triangle(ignite_wing_lx, ignite_wing_ly, ignite_tip_x, ignite_tip_y,
                ignite_wing_rx, ignite_wing_ry, false);
            draw_set_color(make_color_rgb(255, 220, 125));
            draw_line_width(ignite_head_x, ignite_head_y, ignite_tip_x, ignite_tip_y, 4);

            // 沿轨迹散开的短焰屑，方向跟随火舌而非随机散射。
            for (var ignite_spark = 0; ignite_spark < 7; ignite_spark++)
            {
                var spark_t = 0.18 + ignite_spark * 0.105;
                var spark_wave = sin(spark_t * 10 + t * 15) * 13 * (1 - spark_t);
                var spark_x = lerp(fx.sx, ignite_head_x, spark_t)
                    + lengthdir_x(spark_wave, ignite_perp);
                var spark_y = lerp(fx.sy, ignite_head_y, spark_t)
                    + lengthdir_y(spark_wave, ignite_perp);
                var spark_side = (ignite_spark mod 2 == 0) ? 1 : -1;
                var spark_len = 10 + (ignite_spark mod 3) * 5;
                draw_set_alpha(alpha * (1 - spark_t * 0.5));
                draw_set_color(make_color_rgb(255, 165, 55));
                draw_line_width(spark_x, spark_y,
                    spark_x + lengthdir_x(spark_len, ignite_dir + spark_side * (24 + ignite_spark * 3)),
                    spark_y + lengthdir_y(spark_len, ignite_dir + spark_side * (24 + ignite_spark * 3)), 3);
            }

            if (t > 0.58)
            {
                var ignite_hit = clamp((t - 0.58) / 0.42, 0, 1);
                var ignite_bloom = 1 - power(1 - ignite_hit, 2);
                var ignite_fade = 1 - ignite_hit * 0.35;

                // 命中时先形成贴近目标的火核，再向外翻卷成不规则焰瓣。
                draw_set_alpha(alpha * 0.22 * ignite_fade);
                draw_set_color(make_color_rgb(255, 75, 12));
                draw_circle(fx.tx, fx.ty, 24 + ignite_bloom * 62, true);
                draw_set_alpha(alpha * ignite_fade);
                draw_set_color(make_color_rgb(255, 145, 35));
                draw_circle(fx.tx, fx.ty, 13 + ignite_bloom * 26, true);
                draw_set_color(make_color_rgb(255, 235, 165));
                draw_circle(fx.tx, fx.ty, 7 + ignite_bloom * 10, true);

                for (var ignite_petal = 0; ignite_petal < 9; ignite_petal++)
                {
                    var petal_a = ignite_petal * 40 + 9;
                    var petal_len = 30 + ignite_bloom * (28 + (ignite_petal mod 3) * 12);
                    var petal_w = 8 + ignite_bloom * 5;
                    var petal_base_x = fx.tx + lengthdir_x(10, petal_a);
                    var petal_base_y = fx.ty + lengthdir_y(10, petal_a);
                    var petal_tip_x = fx.tx + lengthdir_x(petal_len, petal_a + sin(t * 18 + ignite_petal) * 7);
                    var petal_tip_y = fx.ty + lengthdir_y(petal_len, petal_a + sin(t * 18 + ignite_petal) * 7);
                    var petal_left_x = petal_base_x + lengthdir_x(petal_w, petal_a + 90);
                    var petal_left_y = petal_base_y + lengthdir_y(petal_w, petal_a + 90);
                    var petal_right_x = petal_base_x + lengthdir_x(petal_w, petal_a - 90);
                    var petal_right_y = petal_base_y + lengthdir_y(petal_w, petal_a - 90);

                    draw_set_alpha(alpha * ignite_fade);
                    draw_set_color(make_color_rgb(225, 70, 18));
                    draw_triangle(petal_left_x, petal_left_y, petal_tip_x, petal_tip_y,
                        petal_base_x, petal_base_y, false);
                    draw_set_color(make_color_rgb(255, 155, 38));
                    draw_triangle(petal_base_x, petal_base_y, petal_tip_x, petal_tip_y,
                        petal_right_x, petal_right_y, false);
                    draw_set_color(make_color_rgb(255, 225, 145));
                    draw_line_width(petal_base_x, petal_base_y, petal_tip_x, petal_tip_y, 2);

                    // 每片焰瓣内部增加分叉焰脉与侧缘亮线，避免三角片显得像平面纸片。
                    var petal_mid_x = lerp(petal_base_x, petal_tip_x, 0.56);
                    var petal_mid_y = lerp(petal_base_y, petal_tip_y, 0.56);
                    var petal_vein_side = (ignite_petal mod 2 == 0) ? 1 : -1;
                    var petal_vein_x = petal_mid_x + lengthdir_x(petal_w * 0.72, petal_a + petal_vein_side * 90);
                    var petal_vein_y = petal_mid_y + lengthdir_y(petal_w * 0.72, petal_a + petal_vein_side * 90);
                    draw_set_alpha(alpha * ignite_fade * 0.82);
                    draw_set_color(make_color_rgb(255, 235, 170));
                    draw_line_width(petal_base_x, petal_base_y, petal_mid_x, petal_mid_y, 1.5);
                    draw_line_width(petal_mid_x, petal_mid_y, petal_vein_x, petal_vein_y, 1);
                    draw_set_color(make_color_rgb(255, 195, 85));
                    draw_line_width(petal_left_x, petal_left_y,
                        lerp(petal_left_x, petal_tip_x, 0.72),
                        lerp(petal_left_y, petal_tip_y, 0.72), 1.2);
                    draw_line_width(petal_right_x, petal_right_y,
                        lerp(petal_right_x, petal_tip_x, 0.72),
                        lerp(petal_right_y, petal_tip_y, 0.72), 1.2);
                }

                // 焰瓣之间穿插短小的弧形火丝，补足火冠内部的空隙。
                for (var ignite_filament = 0; ignite_filament < 7; ignite_filament++)
                {
                    var filament_a = ignite_filament * 51.4 + 24;
                    var filament_r1 = 17 + ignite_bloom * 13;
                    var filament_r2 = 30 + ignite_bloom * (18 + (ignite_filament mod 3) * 6);
                    var filament_bend = (ignite_filament mod 2 == 0) ? 13 : -13;
                    var filament_x1 = fx.tx + lengthdir_x(filament_r1, filament_a);
                    var filament_y1 = fx.ty + lengthdir_y(filament_r1 * 0.72, filament_a);
                    var filament_xm = fx.tx + lengthdir_x((filament_r1 + filament_r2) * 0.5, filament_a + filament_bend);
                    var filament_ym = fx.ty + lengthdir_y((filament_r1 + filament_r2) * 0.36, filament_a + filament_bend);
                    var filament_x2 = fx.tx + lengthdir_x(filament_r2, filament_a + filament_bend * 0.35);
                    var filament_y2 = fx.ty + lengthdir_y(filament_r2 * 0.72, filament_a + filament_bend * 0.35);
                    draw_set_alpha(alpha * ignite_fade * 0.78);
                    draw_set_color(make_color_rgb(255, 190, 75));
                    draw_line_width(filament_x1, filament_y1, filament_xm, filament_ym, 2);
                    draw_set_color(make_color_rgb(255, 235, 165));
                    draw_line_width(filament_xm, filament_ym, filament_x2, filament_y2, 1.2);
                }

                // 火花沿着花冠外缘掠出，形成有方向的余焰。
                for (var ignite_ember = 0; ignite_ember < 12; ignite_ember++)
                {
                    var ember_a = ignite_ember * 30 + 14;
                    var ember_r = 34 + ignite_bloom * (38 + (ignite_ember mod 4) * 7);
                    var ember_x = fx.tx + lengthdir_x(ember_r, ember_a);
                    var ember_y = fx.ty + lengthdir_y(ember_r * 0.72, ember_a);
                    draw_set_alpha(alpha * ignite_fade * 0.8);
                    draw_set_color(make_color_rgb(255, 190, 75));
                    draw_line_width(ember_x, ember_y,
                        ember_x + lengthdir_x(10 + (ignite_ember mod 3) * 4, ember_a + 22),
                        ember_y + lengthdir_y(10 + (ignite_ember mod 3) * 4, ember_a + 22), 2);
                }
            }
        }
        break;

        case "frost_shatter":
        {
            // 霜碎：一枚有厚度的冰晶从高处坠落，命中后沿冰面崩裂。
            var shatter_fall = clamp(t / 0.58, 0, 1);
            var shatter_ease = shatter_fall * shatter_fall * (3 - 2 * shatter_fall);
            var shatter_x = lerp(fx.sx, fx.tx, shatter_ease);
            var shatter_y = lerp(fx.sy, fx.ty, shatter_ease);
            var shatter_angle = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
            var shatter_len = 72;
            var shatter_w = 21;

            if (t < 0.62)
            {
                // 冰晶主脊与两侧切面，不用单一粗光束代替晶体。
                var shard_tip_x = shatter_x + lengthdir_x(shatter_len, shatter_angle);
                var shard_tip_y = shatter_y + lengthdir_y(shatter_len, shatter_angle);
                var shard_left_x = shatter_x + lengthdir_x(shatter_w, shatter_angle + 90);
                var shard_left_y = shatter_y + lengthdir_y(shatter_w, shatter_angle + 90);
                var shard_right_x = shatter_x + lengthdir_x(shatter_w, shatter_angle - 90);
                var shard_right_y = shatter_y + lengthdir_y(shatter_w, shatter_angle - 90);
                var shard_back_x = shatter_x - lengthdir_x(30, shatter_angle);
                var shard_back_y = shatter_y - lengthdir_y(30, shatter_angle);

                draw_set_alpha(alpha * 0.28);
                draw_set_color(make_color_rgb(65, 175, 245));
                draw_line_width(shatter_x - lengthdir_x(48, shatter_angle),
                    shatter_y - lengthdir_y(48, shatter_angle), shard_tip_x, shard_tip_y, 22);
                draw_set_alpha(alpha);
                draw_set_color(make_color_rgb(65, 155, 220));
                draw_triangle(shard_left_x, shard_left_y, shard_tip_x, shard_tip_y,
                    shard_back_x, shard_back_y, false);
                draw_set_color(make_color_rgb(145, 220, 250));
                draw_triangle(shard_right_x, shard_right_y, shard_tip_x, shard_tip_y,
                    shard_back_x, shard_back_y, false);
                draw_set_color(make_color_rgb(225, 250, 255));
                draw_line_width(shard_back_x, shard_back_y, shard_tip_x, shard_tip_y, 3);
                draw_line_width(shard_x - lengthdir_x(7, shatter_angle + 90),
                    shard_y - lengthdir_y(7, shatter_angle + 90),
                    shard_tip_x, shard_tip_y, 2);

                // 两侧短促气流与冰屑，强调高速下坠。
                for (var shatter_trail = 0; shatter_trail < 5; shatter_trail++)
                {
                    var trail_side = (shatter_trail mod 2 == 0) ? 1 : -1;
                    var trail_back = 38 + shatter_trail * 12;
                    var trail_side_offset = 25 + (shatter_trail mod 3) * 12;
                    var trail_x1 = shatter_x - lengthdir_x(trail_back, shatter_angle)
                        + lengthdir_x(trail_side_offset * trail_side, shatter_angle + 90);
                    var trail_y1 = shatter_y - lengthdir_y(trail_back, shatter_angle)
                        + lengthdir_y(trail_side_offset * trail_side, shatter_angle + 90);
                    draw_set_alpha(alpha * (0.55 - shatter_trail * 0.07));
                    draw_set_color(make_color_rgb(145, 220, 250));
                    draw_line_width(trail_x1, trail_y1,
                        trail_x1 - lengthdir_x(24, shatter_angle),
                        trail_y1 - lengthdir_y(24, shatter_angle), 2);
                }
            }

            if (t > 0.56)
            {
                var shatter_p = clamp((t - 0.56) / 0.44, 0, 1);
                var shatter_burst = 1 - power(1 - shatter_p, 2);
                var shatter_fade = 1 - shatter_p * 0.72;

                // 冰面裂纹先向外蔓延，再由裂纹边缘崩出不规则冰片。
                draw_set_alpha(alpha * 0.75 * shatter_fade);
                draw_set_color(make_color_rgb(80, 185, 235));
                for (var crack_i = 0; crack_i < 9; crack_i++)
                {
                    var crack_a = crack_i * 40 + 7;
                    var crack_r1 = 8 + shatter_burst * 20;
                    var crack_r2 = 28 + shatter_burst * 86;
                    var crack_mid = crack_r1 + (crack_r2 - crack_r1) * 0.58;
                    var crack_bend = (crack_i mod 2 == 0) ? 11 : -9;
                    var crack_x1 = fx.tx + lengthdir_x(crack_r1, crack_a);
                    var crack_y1 = fx.ty + lengthdir_y(crack_r1 * 0.52, crack_a);
                    var crack_xm = fx.tx + lengthdir_x(crack_mid, crack_a + crack_bend);
                    var crack_ym = fx.ty + lengthdir_y(crack_mid * 0.52, crack_a + crack_bend);
                    var crack_x2 = fx.tx + lengthdir_x(crack_r2, crack_a);
                    var crack_y2 = fx.ty + lengthdir_y(crack_r2 * 0.52, crack_a);
                    draw_line_width(crack_x1, crack_y1, crack_xm, crack_ym, 3);
                    draw_line_width(crack_xm, crack_ym, crack_x2, crack_y2, 2);
                    draw_set_color(make_color_rgb(195, 240, 255));
                    draw_line_width(crack_x1, crack_y1, crack_xm, crack_ym, 1);
                    draw_set_color(make_color_rgb(80, 185, 235));
                }

                for (var shatter_piece = 0; shatter_piece < 11; shatter_piece++)
                {
                    var piece_a = shatter_piece * 32.727 + 13;
                    var piece_dist = 22 + shatter_burst * (48 + (shatter_piece mod 4) * 12);
                    var piece_x = fx.tx + lengthdir_x(piece_dist, piece_a);
                    var piece_y = fx.ty + lengthdir_y(piece_dist * 0.58, piece_a);
                    var piece_size = (8 + (shatter_piece mod 3) * 4) * (1 - shatter_p * 0.22);
                    var piece_tip_x = piece_x + lengthdir_x(piece_size * 1.8, piece_a + 18);
                    var piece_tip_y = piece_y + lengthdir_y(piece_size * 1.8, piece_a + 18);
                    var piece_back_x = piece_x - lengthdir_x(piece_size, piece_a + 90);
                    var piece_back_y = piece_y - lengthdir_y(piece_size * 0.55, piece_a + 90);
                    var piece_front_x = piece_x + lengthdir_x(piece_size, piece_a + 90);
                    var piece_front_y = piece_y + lengthdir_y(piece_size * 0.55, piece_a + 90);
                    draw_set_alpha(alpha * shatter_fade);
                    draw_set_color(make_color_rgb(75, 165, 220));
                    draw_triangle(piece_back_x, piece_back_y, piece_tip_x, piece_tip_y,
                        piece_x, piece_y, false);
                    draw_set_color(make_color_rgb(175, 230, 250));
                    draw_triangle(piece_x, piece_y, piece_tip_x, piece_tip_y,
                        piece_front_x, piece_front_y, false);
                    draw_set_color(make_color_rgb(235, 250, 255));
                    draw_line_width(piece_x, piece_y, piece_tip_x, piece_tip_y, 1.5);
                }

                // 中心保留一簇低矮冰晶碎脊，避免只剩一圈抽象光环。
                var core_h = 34 * (1 - shatter_p * 0.35);
                draw_set_alpha(alpha * shatter_fade);
                draw_set_color(make_color_rgb(75, 165, 220));
                draw_triangle(fx.tx - 20, fx.ty + 8, fx.tx - 5, fx.ty - core_h,
                    fx.tx + 2, fx.ty + 10, false);
                draw_set_color(make_color_rgb(155, 220, 245));
                draw_triangle(fx.tx + 2, fx.ty + 10, fx.tx + 13, fx.ty - core_h * 0.72,
                    fx.tx + 24, fx.ty + 8, false);
                draw_set_color(make_color_rgb(235, 250, 255));
                draw_line_width(fx.tx - 5, fx.ty - core_h, fx.tx + 2, fx.ty + 10, 2);
            }
        }
        break;

        case "fireball_volley":
        {
            for (var volley_i = 0; volley_i < 5; volley_i++)
            {
                var volley_t = clamp(t * 1.7 - volley_i * 0.16, 0, 1);
                if (volley_t <= 0) continue;
                var volley_ease = volley_t * volley_t * (3 - 2 * volley_t);
                var volley_x = lerp(fx.sx - 150 + volley_i * 75, fx.tx, volley_ease);
                var volley_y = lerp(fx.sy - 70 + volley_i * 35, fx.ty, volley_ease) - sin(volley_t * 3.14159265) * 55;
                draw_set_alpha(alpha);
                draw_set_color(make_color_rgb(255, 80, 20));
                draw_circle(volley_x, volley_y, 19, false);
                draw_set_color(make_color_rgb(255, 205, 75));
                draw_circle(volley_x, volley_y, 11, false);
                draw_set_color(c_white);
                draw_circle(volley_x - 3, volley_y - 3, 4, false);
            }
            if (t > 0.7)
            {
                var volley_hit = clamp((t - 0.7) / 0.3, 0, 1);
                draw_set_color(make_color_rgb(255, 105, 25));
                draw_circle(fx.tx, fx.ty, 30 + volley_hit * 65, true);
            }
        }
        break;

        case "fireball_aoe":
        {
            var aoe_p = clamp(t, 0, 1);
            var aoe_r = 18 + sin(t * 22) * 4;
            draw_set_alpha(alpha * 0.6);
            draw_set_color(make_color_rgb(255, 80, 20));
            draw_circle(fx.tx, fx.ty, aoe_r * 2.5, true);
            draw_set_alpha(alpha);
            draw_set_color(make_color_rgb(255, 175, 45));
            draw_circle(fx.tx, fx.ty, aoe_r, false);
            draw_set_color(c_white);
            draw_circle(fx.tx, fx.ty, aoe_r * 0.45, false);
            if (t > 0.25)
            {
                var aoe_burst = clamp((t - 0.25) / 0.75, 0, 1);
                for (var aoe_ray = 0; aoe_ray < 8; aoe_ray++)
                {
                    var aoe_a = aoe_ray * 45;
                    draw_set_color(make_color_rgb(255, 125, 30));
                    draw_line_width(fx.tx + lengthdir_x(10, aoe_a), fx.ty + lengthdir_y(10, aoe_a),
                        fx.tx + lengthdir_x(20 + aoe_burst * 62, aoe_a), fx.ty + lengthdir_y(20 + aoe_burst * 62, aoe_a), 6);
                }
            }
        }
        break;

        case "frost_chain":
        {
            // 锁链从目标周围的空间直接显现，随后向身体收紧；不从施法者处飞来。
            var chain_p = clamp(t, 0, 1);
            var chain_radius = (chain_p < 0.62)
                ? lerp(112, 54, chain_p / 0.62)
                : 54 + sin((chain_p - 0.62) * 38) * 3;
            var chain_wobble = (chain_p > 0.62 && chain_p < 0.9)
                ? sin(chain_p * 115) * 5 : 0;
            for (var chain_i = 0; chain_i < 4; chain_i++)
            {
                var chain_a = chain_i * 90 + 18;
                var chain_x1 = fx.tx + lengthdir_x(chain_radius, chain_a) + chain_wobble;
                var chain_y1 = fx.ty - 10 + lengthdir_y(chain_radius * 0.72, chain_a);
                var chain_x2 = fx.tx + lengthdir_x(chain_radius, chain_a + 145) + chain_wobble;
                var chain_y2 = fx.ty - 10 + lengthdir_y(chain_radius * 0.72, chain_a + 145);
                draw_set_alpha(alpha * 0.9);
                draw_set_color(make_color_rgb(55, 155, 225));
                draw_line_width(chain_x1, chain_y1, chain_x2, chain_y2, 10);
                draw_set_color(make_color_rgb(185, 235, 255));
                draw_line_width(chain_x1, chain_y1, chain_x2, chain_y2, 4);
                // 链节的短横纹，形成金属链而非光束。
                for (var link_i = 0; link_i < 5; link_i++)
                {
                    var link_t = (link_i + 0.5) / 5;
                    var link_x = lerp(chain_x1, chain_x2, link_t);
                    var link_y = lerp(chain_y1, chain_y2, link_t);
                    draw_set_color(c_white);
                    draw_line_width(link_x - 5, link_y - 5, link_x + 5, link_y + 5, 2);
                }
            }
            if (chain_p > 0.62)
            {
                var flash_p = clamp((chain_p - 0.62) / 0.28, 0, 1);
                draw_set_alpha((1 - flash_p) * 0.58);
                draw_set_color(make_color_rgb(95, 205, 255));
                draw_circle(fx.tx, fx.ty - 8, 76 + flash_p * 25, true);
                draw_set_alpha(alpha);
                draw_set_color(make_color_rgb(175, 235, 255));
                draw_circle(fx.tx, fx.ty - 8, 62 + sin(chain_p * 90) * 5, false);
                // 结冰时的短促蓝白闪电裂纹。
                for (var frost_ray = 0; frost_ray < 8; frost_ray++)
                {
                    var ray_a = frost_ray * 45 + 12;
                    draw_line_width(fx.tx + lengthdir_x(48, ray_a), fx.ty - 8 + lengthdir_y(36, ray_a),
                        fx.tx + lengthdir_x(82, ray_a), fx.ty - 8 + lengthdir_y(62, ray_a), 3);
                }
            }
        }
        break;

        case "rock_bind":
        {
            // 岩缚：地脉先在目标脚下裂开，随后数道厚重岩带从地面翻起，
            // 沿不同高度交错扣住目标；表现为岩层束缚，而不是几根发光线。
            var bind_p = clamp(t, 0, 1);
            var bind_rise = clamp(bind_p / 0.42, 0, 1);
            var bind_lock = clamp((bind_p - 0.28) / 0.46, 0, 1);
            var bind_fade = clamp((bind_p - 0.84) / 0.16, 0, 1);
            var bind_live = 1 - bind_fade;
            var bind_cx = fx.tx;
            var bind_cy = fx.ty + 8;
            var bind_cols = [
                make_color_rgb(91, 111, 126), make_color_rgb(119, 139, 151),
                make_color_rgb(145, 161, 168), make_color_rgb(176, 190, 192),
                make_color_rgb(207, 218, 215)
            ];

            // 地面先出现不规则裂隙，裂纹从目标脚边向外分叉。
            draw_set_alpha(alpha * bind_live * 0.48);
            draw_set_color(make_color_rgb(105, 137, 151));
            draw_ellipse(bind_cx - 66, bind_cy + 22, bind_cx + 66, bind_cy + 42, false);
            for (var bind_crack = 0; bind_crack < 7; bind_crack++)
            {
                var bind_ca = bind_crack * 51 + 8;
                var bind_cx1 = bind_cx + lengthdir_x(18, bind_ca);
                var bind_cy1 = bind_cy + 30 + lengthdir_y(7, bind_ca);
                var bind_cx2 = bind_cx + lengthdir_x(48 + (bind_crack mod 3) * 7, bind_ca);
                var bind_cy2 = bind_cy + 30 + lengthdir_y(16, bind_ca);
                draw_line_width(bind_cx1, bind_cy1, bind_cx2, bind_cy2, 2.2);
                draw_line_width(bind_cx2, bind_cy2,
                    bind_cx2 + lengthdir_x(12, bind_ca + 24),
                    bind_cy2 + lengthdir_y(8, bind_ca + 24), 1.3);
            }

            // 五道岩带由地面向上翻起，彼此高度和倾斜角不同，形成真正的交错束缚。
            for (var bind_i = 0; bind_i < 5; bind_i++)
            {
                var bind_a = bind_i * 72 + 18;
                var bind_side = (bind_i mod 2 == 0) ? -1 : 1;
                var bind_h = 22 + (bind_i mod 3) * 24;
                var bind_len = 26 + bind_rise * (48 + (bind_i mod 2) * 13);
                var bind_x1 = bind_cx + lengthdir_x(bind_len, bind_a);
                var bind_y1 = bind_cy + 30 - bind_rise * bind_h;
                var bind_x2 = bind_cx + lengthdir_x(9 + bind_lock * 9, bind_a + 12);
                var bind_y2 = bind_cy - 20 - bind_lock * (18 + (bind_i mod 2) * 13);
                var bind_w = 10 + (bind_i mod 2) * 2;

                // 岩带主体厚实不规则，外缘带有凸起的石棱。
                draw_set_alpha(alpha * bind_live * 0.9);
                draw_set_color(bind_cols[bind_i]);
                draw_line_width(bind_x1, bind_y1, bind_x2, bind_y2, bind_w * 2.1);
                draw_set_color(make_color_rgb(72, 91, 106));
                draw_line_width(bind_x1 + bind_side * 5, bind_y1 + 3,
                    bind_x2 + bind_side * 5, bind_y2 + 3, 3.2);

                // 每道岩带有分段石板切面，不是一条连续的光束。
                for (var bind_plate = 0; bind_plate < 3; bind_plate++)
                {
                    var bind_u = 0.22 + bind_plate * 0.29;
                    var bind_px = lerp(bind_x1, bind_x2, bind_u);
                    var bind_py = lerp(bind_y1, bind_y2, bind_u);
                    var bind_pa = point_direction(bind_x1, bind_y1, bind_x2, bind_y2) + 90;
                    var bind_pw = bind_w * (0.72 + (bind_plate mod 2) * 0.2);
                    var bind_tip_x = bind_px + lengthdir_x(bind_pw, bind_pa);
                    var bind_tip_y = bind_py + lengthdir_y(bind_pw, bind_pa);
                    draw_set_alpha(alpha * bind_live * 0.78);
                    draw_set_color(bind_cols[min(4, bind_i + 1)]);
                    draw_triangle(bind_px - lengthdir_x(bind_pw, bind_pa),
                        bind_py - lengthdir_y(bind_pw, bind_pa),
                        bind_tip_x, bind_tip_y,
                        bind_px + lengthdir_x(7, bind_pa + 90),
                        bind_py + lengthdir_y(7, bind_pa + 90), false);
                    draw_set_alpha(alpha * bind_live * 0.72);
                    draw_set_color(make_color_rgb(218, 229, 224));
                    draw_line_width(bind_px - lengthdir_x(bind_pw * 0.65, bind_pa),
                        bind_py - lengthdir_y(bind_pw * 0.65, bind_pa),
                        bind_px + lengthdir_x(bind_pw * 0.65, bind_pa),
                        bind_py + lengthdir_y(bind_pw * 0.65, bind_pa), 1.2);
                }

                // 岩带边缘的短裂纹与矿物亮点。
                draw_set_alpha(alpha * bind_live * 0.72);
                draw_set_color(make_color_rgb(213, 224, 220));
                draw_line_width(bind_x1 + 3, bind_y1 - 3,
                    lerp(bind_x1, bind_x2, 0.38) + 2,
                    lerp(bind_y1, bind_y2, 0.38) - 4, 1.5);
                draw_set_color(make_color_rgb(91, 121, 137));
                draw_line_width(lerp(bind_x1, bind_x2, 0.62),
                    lerp(bind_y1, bind_y2, 0.62),
                    lerp(bind_x1, bind_x2, 0.72) + bind_side * 5,
                    lerp(bind_y1, bind_y2, 0.72) + 4, 1.8);
            }

            // 交错岩带锁紧时，目标周围浮现几块楔形岩片，强调“扣住”而非光环。
            for (var bind_wedge = 0; bind_wedge < 4; bind_wedge++)
            {
                var bind_wa = bind_wedge * 90 + 31;
                var bind_wr = 34 + (bind_wedge mod 2) * 12;
                var bind_wx = bind_cx + lengthdir_x(bind_wr, bind_wa);
                var bind_wy = bind_cy - 8 + lengthdir_y(bind_wr * 0.58, bind_wa);
                var bind_wtip_x = bind_wx + lengthdir_x(15 + bind_lock * 7, bind_wa + 90);
                var bind_wtip_y = bind_wy + lengthdir_y(15 + bind_lock * 7, bind_wa + 90);
                draw_set_alpha(alpha * bind_live * bind_lock * 0.86);
                draw_set_color(make_color_rgb(113, 137, 151));
                draw_triangle(bind_wx - 8, bind_wy - 5, bind_wx + 8, bind_wy + 5,
                    bind_wtip_x, bind_wtip_y, false);
                draw_set_color(make_color_rgb(211, 225, 222));
                draw_line_width(bind_wx, bind_wy, bind_wtip_x, bind_wtip_y, 1.8);
            }

            // 最后一道低矮地脉压痕，保留裂隙而不画成规整圆圈。
            draw_set_alpha(alpha * bind_live * 0.5);
            draw_set_color(make_color_rgb(133, 164, 174));
            _draw_vfx_ellipse_arc(bind_cx, bind_cy + 30, 67, 17, 194, 338, 2.2);
            _draw_vfx_ellipse_arc(bind_cx, bind_cy + 30, 56, 12, 18, 146, 1.4);
        }
        break;

        case "thousand_winds":
        {
            // 千风所指：六道清晰可辨的风刃从角色周围的大范围汇聚，
            // 刃尖统一指向施法者，像一阵由四面八方归来的风刃之潮。
            var thousand_p = clamp(t, 0, 1);
            var thousand_fade = clamp((thousand_p - 0.84) / 0.16, 0, 1);
            var thousand_ease = thousand_p * thousand_p * (3 - 2 * thousand_p);
            var thousand_cx = fx.tx;
            var thousand_cy = fx.ty - 24;
            var thousand_cols = [
                make_color_rgb(55, 160, 205), make_color_rgb(75, 205, 225),
                make_color_rgb(120, 225, 235), make_color_rgb(185, 245, 245),
                make_color_rgb(85, 185, 220), make_color_rgb(215, 250, 250)
            ];

            // 宽阔的风压弧线先在角色周围张开，明确交代“风从四面而来”。
            for (var thousand_arc = 0; thousand_arc < 3; thousand_arc++)
            {
                var thousand_radius = lerp(178 - thousand_arc * 17, 86 - thousand_arc * 10, thousand_ease);
                var thousand_start = 18 + thousand_arc * 112 + thousand_p * (thousand_arc mod 2 == 0 ? 38 : -31);
                var thousand_prev_x = thousand_cx + lengthdir_x(thousand_radius, thousand_start);
                var thousand_prev_y = thousand_cy + lengthdir_y(thousand_radius * 0.58, thousand_start);
                for (var thousand_seg = 1; thousand_seg <= 12; thousand_seg++)
                {
                    var thousand_a = thousand_start + thousand_seg * 7.5;
                    var thousand_x = thousand_cx + lengthdir_x(thousand_radius, thousand_a);
                    var thousand_y = thousand_cy + lengthdir_y(thousand_radius * 0.58, thousand_a);
                    draw_set_alpha(alpha * (1 - thousand_fade) * 0.38);
                    draw_set_color(thousand_cols[thousand_arc * 2]);
                    draw_line_width(thousand_prev_x, thousand_prev_y, thousand_x, thousand_y, 4.5 - thousand_arc * 0.7);
                    thousand_prev_x = thousand_x;
                    thousand_prev_y = thousand_y;
                }
            }

            // 六片大型风刃不是小光点：每片都有宽阔刃身、尖端和贯穿刃身的亮色脊线。
            for (var thousand_i = 0; thousand_i < 6; thousand_i++)
            {
                var thousand_a = thousand_i * 60 + 12 + sin(t * 8 + thousand_i) * 5;
                var thousand_dist = lerp(174 + (thousand_i mod 2) * 20, 42, thousand_ease);
                var thousand_len = 86 + (thousand_i mod 3) * 12;
                var thousand_w = 19 + (thousand_i mod 2) * 7;
                var thousand_bx = thousand_cx + lengthdir_x(thousand_dist, thousand_a);
                var thousand_by = thousand_cy + lengthdir_y(thousand_dist * 0.58, thousand_a);
                var thousand_tip_x = thousand_cx + lengthdir_x(max(12, thousand_dist - thousand_len), thousand_a);
                var thousand_tip_y = thousand_cy + lengthdir_y(max(12, thousand_dist - thousand_len) * 0.58, thousand_a);
                var thousand_nx = lengthdir_x(thousand_w, thousand_a + 90);
                var thousand_ny = lengthdir_y(thousand_w * 0.58, thousand_a + 90);

                draw_set_alpha(alpha * (1 - thousand_fade) * 0.22);
                draw_set_color(thousand_cols[thousand_i]);
                draw_triangle(thousand_bx + thousand_nx * 1.35, thousand_by + thousand_ny * 1.35,
                    thousand_bx - thousand_nx * 1.35, thousand_by - thousand_ny * 1.35,
                    thousand_tip_x, thousand_tip_y, false);

                draw_set_alpha(alpha * (1 - thousand_fade) * 0.88);
                draw_set_color(thousand_cols[thousand_i]);
                draw_triangle(thousand_bx + thousand_nx, thousand_by + thousand_ny,
                    thousand_bx - thousand_nx, thousand_by - thousand_ny,
                    thousand_tip_x, thousand_tip_y, false);

                draw_set_alpha(alpha * (1 - thousand_fade) * 0.9);
                draw_set_color(c_white);
                draw_line_width(
                    thousand_bx + thousand_nx * 0.12,
                    thousand_by + thousand_ny * 0.12,
                    thousand_tip_x, thousand_tip_y, 2.6);

                // 刃尾拖出两道分叉气流，强调前进方向，而不是漂浮符号。
                draw_set_alpha(alpha * (1 - thousand_fade) * 0.55);
                draw_set_color(thousand_cols[thousand_i]);
                draw_line_width(
                    thousand_bx + thousand_nx * 0.7,
                    thousand_by + thousand_ny * 0.7,
                    thousand_bx + lengthdir_x(48, thousand_a + 155),
                    thousand_by + lengthdir_y(28, thousand_a + 155), 4.2);
                draw_line_width(
                    thousand_bx - thousand_nx * 0.7,
                    thousand_by - thousand_ny * 0.7,
                    thousand_bx + lengthdir_x(42, thousand_a + 205),
                    thousand_by + lengthdir_y(25, thousand_a + 205), 3.2);
            }

            // 汇聚终点：胸前出现一道横向风压切面，随后迅速收束。
            var thousand_burst = sin(thousand_p * pi);
            draw_set_alpha(alpha * (1 - thousand_fade) * (0.18 + thousand_burst * 0.3));
            draw_set_color(make_color_rgb(105, 220, 240));
            draw_ellipse(thousand_cx - 54 - thousand_burst * 28, thousand_cy - 24,
                thousand_cx + 54 + thousand_burst * 28, thousand_cy + 24, false);
            draw_set_alpha(alpha * (1 - thousand_fade) * 0.9);
            draw_set_color(c_white);
            draw_line_width(thousand_cx - 48 - thousand_burst * 34, thousand_cy,
                thousand_cx + 48 + thousand_burst * 34, thousand_cy, 5.5);
        }
        break;

        case "wind_garden":
        {
            // 风息庭：不闭合的风涡、层叠羽片、透明风纱与细小气流共同构成庭域。
            var garden_p = clamp(t, 0, 1);
            var garden_fade = clamp((garden_p - 0.82) / 0.18, 0, 1);
            var garden_cx = fx.tx;
            var garden_cy = fx.ty + 18;
            var garden_cols = [make_color_rgb(75, 165, 205), make_color_rgb(105, 210, 225),
                make_color_rgb(190, 235, 235), make_color_rgb(225, 248, 245)];

            // 断续的地面气流轨迹：长短不一，避免形成规则圆环。
            for (var garden_arc = 0; garden_arc < 3; garden_arc++)
            {
                var garden_start = 18 + garden_arc * 117 + t * (garden_arc mod 2 == 0 ? 12 : -9);
                for (var garden_seg = 0; garden_seg < 10; garden_seg++)
                {
                    var garden_a = garden_start + garden_seg * 8.5;
                    var garden_r = 54 + garden_arc * 17 + sin(t * 13 + garden_seg + garden_arc) * 3;
                    var garden_x1 = garden_cx + lengthdir_x(garden_r, garden_a);
                    var garden_y1 = garden_cy + lengthdir_y(garden_r * 0.34, garden_a);
                    var garden_x2 = garden_cx + lengthdir_x(garden_r + 2, garden_a + 5);
                    var garden_y2 = garden_cy + lengthdir_y((garden_r + 2) * 0.34, garden_a + 5);
                    draw_set_alpha(alpha * (1 - garden_fade) * (0.18 + (garden_seg mod 4) * 0.07));
                    draw_set_color(garden_cols[(garden_seg + garden_arc) mod 4]);
                    draw_line_width(garden_x1, garden_y1, garden_x2, garden_y2, 1 + (garden_seg mod 3) * 0.45);
                }
            }

            // 七片具有主羽轴、羽枝和不同色泽的羽片。
            for (var garden_i = 0; garden_i < 7; garden_i++)
            {
                var garden_a = garden_i * 51 + t * (garden_i mod 2 == 0 ? 72 : -58);
                var garden_r = 46 + (garden_i mod 4) * 13;
                var garden_x = garden_cx + lengthdir_x(garden_r, garden_a);
                var garden_y = garden_cy - 26 + lengthdir_y(garden_r * 0.55, garden_a);
                var garden_len = 19 + (garden_i mod 3) * 5;
                var garden_tip_x = garden_x + lengthdir_x(garden_len, garden_a + 76);
                var garden_tip_y = garden_y + lengthdir_y(garden_len * 0.65, garden_a + 76);
                var garden_col = garden_cols[garden_i mod 4];

                draw_set_alpha(alpha * (1 - garden_fade) * 0.22);
                draw_set_color(garden_col);
                draw_line_width(garden_x, garden_y, garden_tip_x, garden_tip_y, 9 + (garden_i mod 2) * 3);
                draw_set_alpha(alpha * (1 - garden_fade) * 0.86);
                draw_set_color(garden_col);
                draw_line_width(garden_x, garden_y, garden_tip_x, garden_tip_y, 3.5);
                draw_set_alpha(alpha * (1 - garden_fade) * 0.8);
                draw_set_color(c_white);
                draw_line_width(garden_x + 1, garden_y, garden_tip_x, garden_tip_y, 0.8);

                for (var garden_v = 0; garden_v < 3; garden_v++)
                {
                    var garden_u = 0.28 + garden_v * 0.2;
                    var garden_bx = lerp(garden_x, garden_tip_x, garden_u);
                    var garden_by = lerp(garden_y, garden_tip_y, garden_u);
                    var garden_side = (garden_v mod 2 == 0) ? -1 : 1;
                    draw_set_alpha(alpha * (1 - garden_fade) * 0.55);
                    draw_set_color(garden_cols[(garden_i + garden_v + 1) mod 4]);
                    draw_line_width(garden_bx, garden_by,
                        garden_bx + lengthdir_x(7 + garden_v * 2, garden_a + garden_side * 90),
                        garden_by + lengthdir_y(5 + garden_v, garden_a + garden_side * 90), 1.2);
                }
            }

            // 肩侧上升的细风丝，分别带有不同弧度和速度。
            for (var garden_stream = 0; garden_stream < 6; garden_stream++)
            {
                var garden_side = (garden_stream mod 2 == 0) ? -1 : 1;
                var garden_phase = t * (210 + garden_stream * 13) + garden_stream * 61;
                var garden_prev_x = garden_cx + garden_side * (48 + sin(garden_phase) * 9);
                var garden_prev_y = garden_cy + 35;
                for (var garden_j = 1; garden_j <= 6; garden_j++)
                {
                    var garden_u = garden_j / 6;
                    var garden_nx = garden_cx + garden_side * (48 - garden_u * 29 + sin(garden_phase + garden_u * 150) * 8);
                    var garden_ny = garden_cy + 35 - garden_u * 112;
                    draw_set_alpha(alpha * (1 - garden_fade) * (0.12 + 0.38 * sin(garden_u * pi)));
                    draw_set_color(garden_cols[(garden_stream + garden_j) mod 4]);
                    draw_line_width(garden_prev_x, garden_prev_y, garden_nx, garden_ny, 2.4 - garden_u * 1.5);
                    garden_prev_x = garden_nx;
                    garden_prev_y = garden_ny;
                }
            }
            // 偶发的水滴状风露与细小亮片。
            for (var garden_spark = 0; garden_spark < 11; garden_spark++)
            {
                var garden_sa = garden_spark * 32 + t * (garden_spark mod 2 == 0 ? 44 : -31);
                var garden_sr = 66 + (garden_spark mod 3) * 12;
                var garden_sx = garden_cx + lengthdir_x(garden_sr, garden_sa);
                var garden_sy = garden_cy - 20 + lengthdir_y(garden_sr * 0.55, garden_sa);
                draw_set_alpha(alpha * (1 - garden_fade) * 0.72);
                draw_set_color(garden_spark mod 4 == 0 ? c_white : garden_cols[garden_spark mod 4]);
                draw_ellipse(garden_sx - 1.2, garden_sy - 3, garden_sx + 1.2, garden_sy + 3, false);
            }
        }
        break;

        case "frost_guard":
        {
            // 冰寒·落雨：寒气先在角色上方凝成冰云，随后悬起一圈朝下的冰棱，
            // 冰棱向外散开并落下细密冰雨，表示下一张霜落将扩散至所有敌人。
            var rain_p = clamp(t, 0, 1);
            var rain_fade = clamp((rain_p - 0.78) / 0.22, 0, 1);
            var rain_alpha = alpha * (1 - rain_fade);
            var cloud_y = fx.ty - 92;
            var cloud_rise = clamp(rain_p / 0.22, 0, 1);
            var cloud_breathe = sin(t * 20) * 3;

            // 上方凝结的冷雾：由数段弧线组成，不做普通圆形护盾。
            draw_set_alpha(rain_alpha * 0.18);
            draw_set_color(make_color_rgb(70, 165, 225));
            draw_circle(fx.tx, cloud_y, 48 + cloud_rise * 12 + cloud_breathe, false);
            draw_set_alpha(rain_alpha * 0.62);
            draw_set_color(make_color_rgb(150, 220, 250));
            for (var rain_cloud_seg = 0; rain_cloud_seg < 7; rain_cloud_seg++)
            {
                var cloud_a1 = 198 + rain_cloud_seg * 24;
                var cloud_a2 = cloud_a1 + 17;
                var cloud_r = 43 + sin(t * 13 + rain_cloud_seg) * 3;
                draw_line_width(
                    fx.tx + lengthdir_x(cloud_r, cloud_a1),
                    cloud_y + lengthdir_y(cloud_r * 0.42, cloud_a1),
                    fx.tx + lengthdir_x(cloud_r, cloud_a2),
                    cloud_y + lengthdir_y(cloud_r * 0.42, cloud_a2), 4);
            }

            // 冰棱围绕云层悬停，尖端朝下，轮廓逐渐清晰。
            for (var rain_shard = 0; rain_shard < 9; rain_shard++)
            {
                var shard_a = rain_shard * 40 + rain_p * 16;
                var shard_x = fx.tx + lengthdir_x(76, shard_a);
                var shard_y = cloud_y + lengthdir_y(26, shard_a);
                var shard_len = 30 + (rain_shard mod 3) * 8;
                var shard_w = 8 + (rain_shard mod 2) * 3;
                var shard_tip_x = shard_x + lengthdir_x(shard_len, 90);
                var shard_tip_y = shard_y + lengthdir_y(shard_len, 90);
                draw_set_alpha(rain_alpha * 0.78);
                draw_set_color(make_color_rgb(75, 175, 235));
                draw_triangle(shard_x - shard_w, shard_y - 3,
                    shard_x + shard_w, shard_y - 3, shard_tip_x, shard_tip_y, false);
                draw_set_color(make_color_rgb(205, 245, 255));
                draw_line_width(shard_x, shard_y - 2, shard_tip_x, shard_tip_y, 3.8);
            }

            // 细小冰雨分批落下，轨迹从云层向外张开，避免看起来像攻击敌人的投射物。
            for (var rain_drop = 0; rain_drop < 15; rain_drop++)
            {
                var drop_phase = frac(rain_p * 1.8 + rain_drop * 0.137);
                var drop_side = (rain_drop - 7) * 12;
                var drop_x = fx.tx + drop_side + sin(t * 17 + rain_drop * 2) * 5;
                var drop_y = cloud_y + 12 + drop_phase * 78;
                var drop_len = 13 + (rain_drop mod 3) * 5;
                draw_set_alpha(rain_alpha * (0.72 - drop_phase * 0.22));
                draw_set_color(make_color_rgb(115, 205, 250));
                draw_line_width(drop_x, drop_y, drop_x - 4, drop_y + drop_len, 4.5);
                draw_set_color(c_white);
                draw_circle(drop_x, drop_y + drop_len, 3.2, false);
            }

            // 脚下出现淡淡的霜纹，与上方冰云呼应，强调这是持续待发的状态。
            draw_set_alpha(rain_alpha * 0.42);
            draw_set_color(make_color_rgb(110, 205, 245));
            draw_circle(fx.tx, fx.ty + 34, 42 + sin(t * 18) * 4, true);
            draw_set_alpha(rain_alpha * 0.72);
            draw_set_color(make_color_rgb(195, 240, 255));
            for (var rain_rune = 0; rain_rune < 6; rain_rune++)
            {
                var rune_a = rain_rune * 60 + rain_p * 22;
                var rune_x = fx.tx + lengthdir_x(42, rune_a);
                var rune_y = fx.ty + 34 + lengthdir_y(15, rune_a);
                draw_line_width(rune_x - 5, rune_y, rune_x + 5, rune_y, 2);
                draw_line_width(rune_x, rune_y - 5, rune_x, rune_y + 5, 2);
            }
        }
        break;

        case "starfire_surge":
        {
            // 星火与燎原：星焰在肩胸高度点燃，向两侧绽成环状火冠，
            // 明确离开裙摆与腿部；主体是星焰花瓣，不是从下往上的火柱。
            var surge_p = clamp(t, 0, 1);
            var surge_burst = clamp(surge_p / 0.42, 0, 1);
            var surge_fade = 1 - clamp((surge_p - 0.82) / 0.18, 0, 1);
            var surge_x = fx.tx;
            var surge_y = fx.ty - 154;
            var surge_r = lerp(18, 78, surge_burst);

            // 胸肩外侧的短弧星环，分段留白，不铺成整片火色。
            for (var surge_arc = 0; surge_arc < 3; surge_arc++)
            {
                var surge_start = surge_p * (surge_arc mod 2 == 0 ? 92 : -76) + surge_arc * 113;
                var surge_prev_x = surge_x + lengthdir_x(surge_r + surge_arc * 8, surge_start);
                var surge_prev_y = surge_y + lengthdir_y((surge_r + surge_arc * 8) * 0.48, surge_start);
                for (var surge_seg = 1; surge_seg <= 12; surge_seg++)
                {
                    var surge_u = surge_seg / 12;
                    var surge_a = surge_start + surge_u * (104 + surge_arc * 18);
                    var surge_x2 = surge_x + lengthdir_x(surge_r + surge_arc * 8, surge_a);
                    var surge_y2 = surge_y + lengthdir_y((surge_r + surge_arc * 8) * 0.48, surge_a);
                    draw_set_alpha(alpha * surge_fade * sin(surge_u * pi) * 0.42);
                    draw_set_color(make_color_rgb(218, 112 + surge_arc * 18, 49));
                    draw_line_width(surge_prev_x, surge_prev_y, surge_x2, surge_y2, 2.0 - surge_arc * 0.35);
                    draw_set_alpha(alpha * surge_fade * sin(surge_u * pi) * 0.72);
                    draw_set_color(make_color_rgb(255, 218, 145));
                    draw_line_width(surge_prev_x, surge_prev_y - 0.7, surge_x2, surge_y2 - 0.7, 0.9);
                    surge_prev_x = surge_x2;
                    surge_prev_y = surge_y2;
                }
            }

            // 六片短促星焰沿肩胸周围绽放，每片都有独立弯曲的焰尖。
            for (var surge_i = 0; surge_i < 6; surge_i++)
            {
                var surge_a = surge_i * 60 + 30;
                var surge_px = surge_x + lengthdir_x(surge_r, surge_a);
                var surge_py = surge_y + lengthdir_y(surge_r * 0.52, surge_a);
                var surge_len = 17 + surge_burst * 13 + sin(surge_p * 720 + surge_i * 53) * 3;
                var surge_tip_x = surge_px + lengthdir_x(surge_len, surge_a - 18);
                var surge_tip_y = surge_py + lengthdir_y(surge_len, surge_a - 18) - 5;
                draw_set_alpha(alpha * surge_fade * 0.68);
                draw_set_color(make_color_rgb(231, 102, 43));
                draw_line_width(surge_px, surge_py, surge_tip_x, surge_tip_y, 5.2);
                draw_set_alpha(alpha * surge_fade * 0.9);
                draw_set_color(make_color_rgb(255, 201, 106));
                draw_line_width(surge_px + 1, surge_py - 1, surge_tip_x - 2, surge_tip_y - 1, 2.0);
                draw_set_color(make_color_rgb(255, 246, 211));
                draw_circle(surge_tip_x, surge_tip_y, 1.8, false);
            }

            // 中心星核：金白色核心与短星芒，位置固定在上半身。
            draw_set_alpha(alpha * surge_fade * 0.22);
            draw_set_color(make_color_rgb(255, 159, 69));
            draw_circle(surge_x, surge_y, 25 + surge_burst * 9, false);
            draw_set_alpha(alpha * surge_fade * 0.88);
            draw_set_color(make_color_rgb(255, 204, 112));
            draw_circle(surge_x, surge_y, 8 + sin(surge_p * 720) * 1.5, false);
            draw_set_color(make_color_rgb(255, 248, 221));
            draw_circle(surge_x, surge_y, 3.2, false);
            for (var surge_ray = 0; surge_ray < 4; surge_ray++)
            {
                var surge_ra = surge_ray * 90 + 45;
                draw_set_alpha(alpha * surge_fade * 0.68);
                draw_set_color(make_color_rgb(255, 226, 164));
                draw_line_width(surge_x + lengthdir_x(12, surge_ra), surge_y + lengthdir_y(12, surge_ra),
                    surge_x + lengthdir_x(22, surge_ra), surge_y + lengthdir_y(22, surge_ra), 1.4);
            }
        }
        break;

        case "element_ember":
        {
            // 元素余烬：数簇清晰可见的火焰/冰焰/灵焰沿角色全身升腾，不再用小点代替主体。
            var ember_p = clamp(t, 0, 1);
            var ember_fade = clamp((ember_p - 0.78) / 0.22, 0, 1);
            for (var ember_i = 0; ember_i < 8; ember_i++)
            {
                var ember_a = ember_i * 45 + ember_p * 38;
                var ember_r = 58 + (ember_i mod 4) * 18;
                var ember_x = fx.tx + lengthdir_x(ember_r, ember_a);
                var ember_y = fx.ty - 18 - ember_p * (48 + (ember_i mod 3) * 13)
                    + lengthdir_y(ember_r * 0.58, ember_a);
                var ember_col = (ember_i mod 3 == 0) ? make_color_rgb(255, 145, 65)
                    : ((ember_i mod 3 == 1) ? make_color_rgb(115, 205, 245) : make_color_rgb(235, 205, 125));
                draw_set_alpha(alpha * (1 - ember_fade) * 0.85);
                draw_set_color(ember_col);
                var ember_len = 24 + (ember_i mod 3) * 9 + sin(ember_p * 19 + ember_i) * 5;
                var ember_side = ember_a + 90;
                draw_set_alpha(alpha * (1 - ember_fade) * 0.22);
                draw_circle(ember_x, ember_y - ember_len * 0.28, 13 + (ember_i mod 2) * 3, false);
                draw_set_alpha(alpha * (1 - ember_fade) * 0.9);
                draw_line_width(ember_x, ember_y + 8,
                    ember_x + lengthdir_x(ember_len, ember_a - 90),
                    ember_y + lengthdir_y(ember_len, ember_a - 90), 9 + (ember_i mod 2) * 2);
                draw_set_color(make_color_rgb(255, 220, 155));
                draw_line_width(ember_x - 2, ember_y + 5,
                    ember_x + lengthdir_x(ember_len * 0.78, ember_a - 90) - 2,
                    ember_y + lengthdir_y(ember_len * 0.78, ember_a - 90), 3.2);
                draw_set_color(c_white);
                draw_line_width(ember_x - 3, ember_y + 4,
                    ember_x + lengthdir_x(ember_len * 0.42, ember_a - 90) - 3,
                    ember_y + lengthdir_y(ember_len * 0.42, ember_a - 90), 1.2);
            }
        }
        break;

        case "leisure_discard":
        {
            // 休闲时光：手牌化作散落的纸页碎片，旋入弃置涡流，
            // 随后两股暖金色能量从涡流中抽出，回流至苏灵兮。
            var leisure_p = clamp(t, 0, 1);
            var leisure_cx = fx.tx;
            var leisure_cy = fx.ty + 8;
            var leisure_fade = clamp((leisure_p - 0.88) / 0.12, 0, 1);
            var leisure_paper_alpha = alpha * (1 - clamp((leisure_p - 0.56) / 0.24, 0, 1));
            var leisure_vortex_x = leisure_cx - 92;
            var leisure_vortex_y = leisure_cy + 82;

            // 纸页碎片从角色周围不同位置散开，再沿不规则弧线向弃牌涡流坠落。
            for (var leisure_i = 0; leisure_i < 9; leisure_i++)
            {
                var leisure_seed = leisure_i * 40;
                var leisure_angle = leisure_seed + sin(leisure_p * 9 + leisure_i * 1.7) * 22;
                var leisure_start_x = leisure_cx + lengthdir_x(92 + (leisure_i mod 3) * 24, leisure_angle);
                var leisure_start_y = leisure_cy - 28 + lengthdir_y(58 + (leisure_i mod 4) * 16, leisure_angle);
                var leisure_u = clamp(leisure_p * 1.48 - (leisure_i mod 3) * 0.035, 0, 1);
                var leisure_x = lerp(leisure_start_x, leisure_vortex_x, leisure_u)
                    + sin(leisure_u * pi * 2 + leisure_i) * (22 * (1 - leisure_u));
                var leisure_y = lerp(leisure_start_y, leisure_vortex_y, leisure_u)
                    - sin(leisure_u * pi) * (28 + (leisure_i mod 3) * 9);
                var leisure_w = 15 + (leisure_i mod 3) * 4;
                var leisure_h = 22 + (leisure_i mod 4) * 5;
                var leisure_rot = leisure_p * (210 + leisure_i * 19) + leisure_i * 37;
                var leisure_tip_x = leisure_x + lengthdir_x(leisure_h, leisure_rot);
                var leisure_tip_y = leisure_y + lengthdir_y(leisure_h, leisure_rot);
                var leisure_left_x = leisure_x + lengthdir_x(leisure_w, leisure_rot + 145);
                var leisure_left_y = leisure_y + lengthdir_y(leisure_w, leisure_rot + 145);
                var leisure_right_x = leisure_x + lengthdir_x(leisure_w * 0.72, leisure_rot - 128);
                var leisure_right_y = leisure_y + lengthdir_y(leisure_w * 0.72, leisure_rot - 128);
                var leisure_paper_col = [make_color_rgb(224, 210, 177),
                    make_color_rgb(190, 205, 214), make_color_rgb(238, 226, 199),
                    make_color_rgb(171, 184, 195)][leisure_i mod 4];

                draw_set_alpha(leisure_paper_alpha * 0.76);
                draw_set_color(leisure_paper_col);
                draw_triangle(leisure_tip_x, leisure_tip_y, leisure_left_x, leisure_left_y,
                    leisure_right_x, leisure_right_y, false);
                draw_set_alpha(leisure_paper_alpha * 0.92);
                draw_set_color(make_color_rgb(248, 239, 215));
                draw_line_width(leisure_x + lengthdir_x(3, leisure_rot),
                    leisure_y + lengthdir_y(3, leisure_rot), leisure_tip_x, leisure_tip_y, 1.15);
                draw_set_color(make_color_rgb(139, 151, 157));
                draw_line_width(leisure_x, leisure_y,
                    leisure_x + lengthdir_x(leisure_h * 0.52, leisure_rot + 18),
                    leisure_y + lengthdir_y(leisure_h * 0.52, leisure_rot + 18), 0.8);
                draw_set_color(make_color_rgb(255, 246, 220));
                draw_circle(leisure_tip_x, leisure_tip_y, 1.2 + (leisure_i mod 2), false);
            }

            // 弃牌涡流不是完整圆环，而是三段错位的旋转弧线与逐渐收束的细线。
            for (var leisure_ring = 0; leisure_ring < 3; leisure_ring++)
            {
                var leisure_radius = 25 + leisure_ring * 15;
                var leisure_start = leisure_p * (210 + leisure_ring * 32) + leisure_ring * 118;
                var leisure_prev_x = leisure_vortex_x + lengthdir_x(leisure_radius, leisure_start);
                var leisure_prev_y = leisure_vortex_y + lengthdir_y(leisure_radius * 0.48, leisure_start);
                for (var leisure_seg = 1; leisure_seg <= 12; leisure_seg++)
                {
                    var leisure_a = leisure_start + leisure_seg * 13;
                    var leisure_r = leisure_radius + sin(leisure_seg * 0.7 + leisure_p * 18) * 4;
                    var leisure_next_x = leisure_vortex_x + lengthdir_x(leisure_r, leisure_a);
                    var leisure_next_y = leisure_vortex_y + lengthdir_y(leisure_r * 0.48, leisure_a);
                    draw_set_alpha(alpha * (1 - leisure_fade) * (0.58 - leisure_ring * 0.12));
                    draw_set_color(leisure_ring == 1 ? make_color_rgb(183, 194, 202)
                        : make_color_rgb(226, 210, 174));
                    draw_line_width(leisure_prev_x, leisure_prev_y, leisure_next_x, leisure_next_y,
                        leisure_ring == 0 ? 2.2 : 1.15);
                    leisure_prev_x = leisure_next_x;
                    leisure_prev_y = leisure_next_y;
                }
            }

            // 两点费用化为两股不同节奏的金色能量，穿过涡流后回到施法者胸前。
            if (leisure_p > 0.34)
            {
                var leisure_energy_p = clamp((leisure_p - 0.34) / 0.62, 0, 1);
                for (var leisure_stream = 0; leisure_stream < 2; leisure_stream++)
                {
                    var leisure_side = leisure_stream == 0 ? -1 : 1;
                    var leisure_prev_x = leisure_vortex_x + leisure_side * 5;
                    var leisure_prev_y = leisure_vortex_y;
                    for (var leisure_seg = 1; leisure_seg <= 13; leisure_seg++)
                    {
                        var leisure_u = leisure_seg / 13;
                        var leisure_x = lerp(leisure_vortex_x + leisure_side * 5,
                            leisure_cx + leisure_side * 13, leisure_u)
                            + sin(leisure_u * pi * 2 + leisure_stream * 1.4 + leisure_p * 8) * 13;
                        var leisure_y = lerp(leisure_vortex_y,
                            leisure_cy - 28, leisure_u) - sin(leisure_u * pi) * 42;
                        draw_set_alpha(alpha * (1 - leisure_fade) * (0.2 + 0.68 * leisure_u));
                        draw_set_color(leisure_stream == 0 ? make_color_rgb(190, 126, 45)
                            : make_color_rgb(245, 203, 105));
                        draw_line_width(leisure_prev_x, leisure_prev_y, leisure_x, leisure_y,
                            4.2 * (1 - leisure_u) + 0.7);
                        draw_set_color(make_color_rgb(255, 239, 183));
                        draw_line_width(leisure_prev_x, leisure_prev_y, leisure_x, leisure_y, 1);
                        leisure_prev_x = leisure_x;
                        leisure_prev_y = leisure_y;
                    }
                    var leisure_orb_x = leisure_cx + leisure_side * 13;
                    var leisure_orb_y = leisure_cy - 28;
                    draw_set_alpha(alpha * (1 - leisure_fade) * 0.9);
                    draw_set_color(make_color_rgb(255, 218, 129));
                    draw_circle(leisure_orb_x, leisure_orb_y, 3.2, false);
                    draw_set_color(c_white);
                    draw_circle(leisure_orb_x, leisure_orb_y, 1.2, false);
                }
            }
        }
        break;

        case "friendship_oath":
        {
            // 友谊：四枚初始元素印记依次显现，随后由誓约丝线连接到苏灵兮。
            var oath_p = clamp(t, 0, 1);
            var oath_fade = clamp((oath_p - 0.84) / 0.16, 0, 1);
            var oath_cx = fx.tx;
            var oath_cy = fx.ty - 28;
            var oath_cols = [make_color_rgb(244, 139, 165), make_color_rgb(235, 190, 112),
                make_color_rgb(145, 202, 238), make_color_rgb(177, 213, 178)];
            var oath_highs = [make_color_rgb(255, 225, 232), make_color_rgb(255, 241, 205),
                make_color_rgb(226, 244, 255), make_color_rgb(232, 250, 224)];

            // 四枚印记并非规则圆环，而是围绕肩部错落展开。
            for (var oath_i = 0; oath_i < 4; oath_i++)
            {
                var oath_ang = -145 + oath_i * 82 + sin(oath_p * 7 + oath_i) * 8;
                var oath_dist = lerp(24, 94, clamp(oath_p * 1.45 - oath_i * 0.055, 0, 1));
                var oath_x = oath_cx + lengthdir_x(oath_dist, oath_ang);
                var oath_y = oath_cy + lengthdir_y(oath_dist * 0.58, oath_ang);
                var oath_size = 14 + sin(oath_p * 12 + oath_i * 1.8) * 2.5;

                draw_set_alpha(alpha * (1 - oath_fade) * 0.22);
                draw_set_color(oath_cols[oath_i]);
                draw_circle(oath_x, oath_y, oath_size * 2.4, false);
                draw_set_alpha(alpha * (1 - oath_fade) * 0.9);
                draw_set_color(oath_cols[oath_i]);
                draw_line_width(oath_x - oath_size, oath_y,
                    oath_x, oath_y - oath_size * 1.5, 3.0);
                draw_line_width(oath_x, oath_y - oath_size * 1.5,
                    oath_x + oath_size, oath_y, 3.0);
                draw_line_width(oath_x + oath_size, oath_y,
                    oath_x, oath_y + oath_size * 1.2, 3.0);
                draw_line_width(oath_x, oath_y + oath_size * 1.2,
                    oath_x - oath_size, oath_y, 3.0);
                draw_set_color(oath_highs[oath_i]);
                draw_circle(oath_x, oath_y, 4.2, false);
            }

            // 四条不等长的誓约丝线从印记交错回系到胸口，逐渐形成稳定连接。
            for (var oath_stream = 0; oath_stream < 4; oath_stream++)
            {
                var oath_ang = -145 + oath_stream * 82;
                var oath_dist = lerp(18, 72, clamp(oath_p * 1.45 - oath_stream * 0.055, 0, 1));
                var oath_start_x = oath_cx + lengthdir_x(oath_dist, oath_ang);
                var oath_start_y = oath_cy + lengthdir_y(oath_dist * 0.58, oath_ang);
                var oath_prev_x = oath_start_x;
                var oath_prev_y = oath_start_y;
                for (var oath_seg = 1; oath_seg <= 9; oath_seg++)
                {
                    var oath_u = oath_seg / 9;
                    var oath_x = lerp(oath_start_x, oath_cx, oath_u)
                        + sin(oath_u * pi + oath_stream * 0.8 + oath_p * 5) * (9 + oath_stream * 1.5);
                    var oath_y = lerp(oath_start_y, oath_cy + 22, oath_u)
                        + sin(oath_u * pi * 2 + oath_stream) * 5;
                    draw_set_alpha(alpha * (1 - oath_fade) * 0.7 * (1 - oath_u * 0.45));
                    draw_set_color(oath_cols[oath_stream]);
                    draw_line_width(oath_prev_x, oath_prev_y, oath_x, oath_y, 2.1 - oath_u);
                    draw_set_color(oath_highs[oath_stream]);
                    draw_line_width(oath_prev_x, oath_prev_y, oath_x, oath_y, 1.4);
                    oath_prev_x = oath_x;
                    oath_prev_y = oath_y;
                }
            }

            // 誓约完成时，胸前出现短暂的暖白交汇光。
            draw_set_alpha(alpha * (1 - oath_fade) * (0.25 + 0.55 * sin(oath_p * pi)));
            draw_set_color(make_color_rgb(255, 204, 196));
            draw_circle(oath_cx, oath_cy + 22, 15 + sin(oath_p * pi) * 9, false);
            draw_set_alpha(alpha * (1 - oath_fade) * 0.92);
            draw_set_color(c_white);
            draw_circle(oath_cx, oath_cy + 22, 2.5, false);
        }
        break;

        case "card_retain":
        {
            // 保留/友谊：不用卡片矩形表示，而以环绕角色的柔光丝带和羽状光片表现“牵系、留存”。
            var retain_p = clamp(t, 0, 1);
            var retain_fade = clamp((retain_p - 0.82) / 0.18, 0, 1);
            var retain_alpha = alpha * (1 - retain_fade);
            var retain_cx = fx.tx;
            var retain_cy = fx.ty - 18;

            // 两道不闭合的弧形光带，逐渐从两侧靠拢并绕身一周。
            for (var retain_i = 0; retain_i < 2; retain_i++)
            {
                var retain_start = -150 + retain_i * 180 + retain_p * 95;
                var retain_prev_x = retain_cx + lengthdir_x(96, retain_start);
                var retain_prev_y = retain_cy + lengthdir_y(52, retain_start);
                for (var retain_seg = 1; retain_seg <= 12; retain_seg++)
                {
                    var retain_u = retain_seg / 12;
                    var retain_a = retain_start + retain_u * 112;
                    var retain_r = 96 - 15 * sin(retain_u * pi);
                    var retain_x = retain_cx + lengthdir_x(retain_r, retain_a);
                    var retain_y = retain_cy + lengthdir_y(52 - 8 * sin(retain_u * pi), retain_a);
                    draw_set_alpha(retain_alpha * (0.25 + 0.55 * sin(retain_u * pi)));
                    draw_set_color(retain_i == 0 ? make_color_rgb(145, 195, 255) : make_color_rgb(225, 190, 255));
                    draw_line_width(retain_prev_x, retain_prev_y, retain_x, retain_y, 4.2 + sin(retain_u * pi) * 2.2);
                    retain_prev_x = retain_x;
                    retain_prev_y = retain_y;
                }
            }

            // 五枚羽形光片沿弧线漂浮；以短弧与尖端构成，不画矩形卡牌。
            for (var retain_i = 0; retain_i < 5; retain_i++)
            {
                var retain_a = -138 + retain_i * 34 + retain_p * (retain_i mod 2 == 0 ? 48 : -42);
                var retain_r = 82 + sin(retain_p * 9 + retain_i) * 8;
                var retain_x = retain_cx + lengthdir_x(retain_r, retain_a);
                var retain_y = retain_cy + lengthdir_y(31, retain_a);
                var retain_tip_x = retain_x + lengthdir_x(24, retain_a + 90);
                var retain_tip_y = retain_y + lengthdir_y(16, retain_a + 90);
                draw_set_alpha(retain_alpha * 0.78);
                draw_set_color(make_color_rgb(195, 220, 255));
                draw_line_width(retain_x - 9, retain_y + 6, retain_tip_x, retain_tip_y, 5.5);
                draw_set_color(c_white);
                draw_line_width(retain_x - 4, retain_y + 2, retain_tip_x, retain_tip_y, 1.8);
                draw_set_alpha(retain_alpha * 0.8);
                draw_circle(retain_tip_x, retain_tip_y, 4.0, false);
            }
        }
        break;

        case "starter_rush":
        {
            // 初始牌涌现：四股元素流沿弧线向角色汇聚，末端留下细碎灵光。
            var rush_p = clamp(t, 0, 1);
            var rush_fade = clamp((rush_p - 0.78) / 0.22, 0, 1);
            for (var rush_i = 0; rush_i < 4; rush_i++)
            {
                var rush_a = rush_i * 90 + rush_p * 180;
                var rush_r = lerp(104, 28, rush_p);
                var rush_col = [make_color_rgb(255, 145, 75), make_color_rgb(120, 210, 245),
                    make_color_rgb(170, 220, 150), make_color_rgb(190, 165, 255)][rush_i];
                var rush_prev_x = fx.tx + lengthdir_x(rush_r, rush_a);
                var rush_prev_y = fx.ty - 12 + lengthdir_y(rush_r * 0.65, rush_a);
                for (var rush_seg = 1; rush_seg <= 8; rush_seg++)
                {
                    var rush_u = rush_seg / 8;
                    var rush_local_a = rush_a + (rush_u - 0.5) * 32;
                    var rush_local_r = lerp(rush_r, 5, rush_u);
                    var rush_x = fx.tx + lengthdir_x(rush_local_r, rush_local_a);
                    var rush_y = fx.ty - 12 + lengthdir_y(rush_local_r * 0.65, rush_local_a)
                        + sin(rush_u * pi) * (rush_i mod 2 == 0 ? -7 : 7);
                    draw_set_alpha(alpha * (1 - rush_fade) * (0.25 + 0.65 * sin(rush_u * pi)));
                    draw_set_color(rush_col);
                    draw_line_width(rush_prev_x, rush_prev_y, rush_x, rush_y, 4.5 * (1 - rush_u) + 0.8);
                    rush_prev_x = rush_x;
                    rush_prev_y = rush_y;
                }
                draw_set_alpha(alpha * (1 - rush_fade) * 0.9);
                draw_set_color(c_white);
                draw_circle(rush_prev_x, rush_prev_y, 2.2, false);
            }
        }
        break;

        case "feast_of_magic":
        {
            // 唯魔法与美食不可辜负：四枚初始元素徽记化作免费卡牌汇入手中，随后暖绿治愈光环收束。
            var feast_p = clamp(t, 0, 1);
            var feast_fade = clamp((feast_p - 0.84) / 0.16, 0, 1);
            var feast_cols = [make_color_rgb(255, 125, 62), make_color_rgb(105, 195, 245),
                make_color_rgb(150, 210, 145), make_color_rgb(190, 155, 245)];
            var feast_cx = fx.tx;
            var feast_cy = fx.ty - 18;
            for (var feast_i = 0; feast_i < 4; feast_i++)
            {
                var feast_angle = feast_i * 90 + sin(t * 8 + feast_i) * 9;
                var feast_ease = feast_p * feast_p * (3 - 2 * feast_p);
                var feast_dist = lerp(142, 38, feast_ease);
                var feast_x = feast_cx + lengthdir_x(feast_dist, feast_angle);
                var feast_y = feast_cy + lengthdir_y(feast_dist * 0.62, feast_angle);
                var feast_col = feast_cols[feast_i];

                // 每枚徽记有独立的外框、内核和元素纹路。
                draw_set_alpha(alpha * (1 - feast_fade) * 0.22);
                draw_set_color(feast_col);
                draw_circle(feast_x, feast_y, 25 + sin(t * 15 + feast_i) * 3, false);
                draw_set_alpha(alpha * (1 - feast_fade) * 0.9);
                draw_set_color(feast_col);
                draw_line_width(feast_x - 15, feast_y - 10, feast_x, feast_y - 21, 3.4);
                draw_line_width(feast_x, feast_y - 21, feast_x + 15, feast_y - 10, 3.4);
                draw_line_width(feast_x + 15, feast_y - 10, feast_x + 11, feast_y + 15, 3.4);
                draw_line_width(feast_x + 11, feast_y + 15, feast_x - 12, feast_y + 15, 3.4);
                draw_line_width(feast_x - 12, feast_y + 15, feast_x - 15, feast_y - 10, 3.4);
                draw_set_color(c_white);
                draw_circle(feast_x, feast_y, 5.5 + sin(t * 17 + feast_i * 2) * 1.8, false);

                // 向中央输送的细线带有分段亮点，四种元素各自保留色彩。
                var feast_tail_x = feast_x;
                var feast_tail_y = feast_y;
                for (var feast_seg = 1; feast_seg <= 5; feast_seg++)
                {
                    var feast_u = feast_seg / 5;
                    var feast_tx = lerp(feast_x, feast_cx, feast_u);
                    var feast_ty = lerp(feast_y, feast_cy, feast_u)
                        + sin(feast_u * pi) * (feast_i mod 2 == 0 ? -11 : 11);
                    draw_set_alpha(alpha * (1 - feast_fade) * (0.62 - feast_u * 0.35));
                    draw_set_color(feast_col);
                    draw_line_width(feast_tail_x, feast_tail_y, feast_tx, feast_ty, 2.8 - feast_u * 1.7);
                    feast_tail_x = feast_tx;
                    feast_tail_y = feast_ty;
                }
            }

            // 回复生命：三道错位的青绿弧光从胸前扩散，不与四枚元素徽记混成同一形状。
            var feast_heal_r = 12 + feast_p * 44;
            for (var feast_ring = 0; feast_ring < 3; feast_ring++)
            {
                var feast_rr = feast_heal_r + feast_ring * 8;
                draw_set_alpha(alpha * (1 - feast_fade) * (0.58 - feast_ring * 0.13));
                draw_set_color(feast_ring == 1 ? make_color_rgb(195, 245, 190) : make_color_rgb(105, 215, 165));
                _draw_vfx_ellipse_arc(feast_cx, feast_cy + 5, feast_rr, feast_rr * 0.48,
                    205 + feast_ring * 18, 505 - feast_ring * 24, 2.2 - feast_ring * 0.35);
            }
            draw_set_alpha(alpha * (1 - feast_fade) * 0.9);
            draw_set_color(make_color_rgb(225, 255, 220));
            draw_line_width(feast_cx - 8, feast_cy + 5, feast_cx - 2, feast_cy + 11, 3);
            draw_line_width(feast_cx - 2, feast_cy + 11, feast_cx + 10, feast_cy - 5, 3);
        }
        break;

        case "compress_card":
        {
            // 压缩：选中的初始牌被层层折叠成棱晶，随后封入两格倒计时印记。
            var compress_p = clamp(t, 0, 1);
            var compress_fade = clamp((compress_p - 0.84) / 0.16, 0, 1);
            var compress_cx = fx.tx + 12;
            var compress_cy = fx.ty - 25;
            var compress_scale = lerp(1.0, 0.42, compress_p);
            var compress_w = 31 * compress_scale;
            var compress_h = 43 * compress_scale;
            // 金卡压缩：以鎏金、香槟白和少量皇家紫构成高稀有度质感。
            var compress_col = make_color_rgb(224, 166, 58);
            var compress_hi = make_color_rgb(255, 244, 190);
            var compress_mid = make_color_rgb(153, 91, 35);

            // 四角向中心收拢，留下多段折线而非一块矩形。
            var compress_left = compress_cx - compress_w;
            var compress_right = compress_cx + compress_w;
            var compress_top = compress_cy - compress_h;
            var compress_bottom = compress_cy + compress_h;
            var compress_fold = lerp(0, 17, compress_p);
            draw_set_alpha(alpha * (1 - compress_fade) * 0.88);
            draw_set_color(compress_col);
            draw_line_width(compress_left, compress_top, compress_cx - compress_fold, compress_cy - 7, 3);
            draw_line_width(compress_right, compress_top, compress_cx + compress_fold, compress_cy - 7, 3);
            draw_line_width(compress_left, compress_bottom, compress_cx - compress_fold, compress_cy + 7, 3);
            draw_line_width(compress_right, compress_bottom, compress_cx + compress_fold, compress_cy + 7, 3);
            draw_line_width(compress_left, compress_top, compress_left + 7 * compress_scale, compress_bottom - 4 * compress_scale, 1.5);
            draw_line_width(compress_right, compress_top, compress_right - 7 * compress_scale, compress_bottom - 4 * compress_scale, 1.5);

            // 逐渐形成的菱形晶核与错位切面。
            var compress_tip = 12 + compress_p * 10;
            draw_set_alpha(alpha * (1 - compress_fade) * 0.82);
            draw_set_color(compress_mid);
            draw_line_width(compress_cx, compress_cy - compress_tip, compress_cx + compress_tip * 0.72, compress_cy, 2.8);
            draw_line_width(compress_cx + compress_tip * 0.72, compress_cy, compress_cx, compress_cy + compress_tip, 2.8);
            draw_line_width(compress_cx, compress_cy + compress_tip, compress_cx - compress_tip * 0.72, compress_cy, 2.8);
            draw_line_width(compress_cx - compress_tip * 0.72, compress_cy, compress_cx, compress_cy - compress_tip, 2.8);
            draw_set_color(compress_hi);
            draw_line_width(compress_cx - 7, compress_cy - 2, compress_cx + 4, compress_cy - 8, 1.6);
            draw_line_width(compress_cx + 4, compress_cy - 8, compress_cx + 8, compress_cy + 3, 1.6);
            draw_line_width(compress_cx + 8, compress_cy + 3, compress_cx - 3, compress_cy + 9, 1.6);
            draw_line_width(compress_cx - 3, compress_cy + 9, compress_cx - 7, compress_cy - 2, 1.6);

            // 两道短促的紫银色压缩波纹，伴随碎裂光屑被吸入晶核。
            for (var compress_ring = 0; compress_ring < 2; compress_ring++)
            {
                var compress_r = lerp(48 + compress_ring * 13, 18 + compress_ring * 8, compress_p);
                draw_set_alpha(alpha * (1 - compress_fade) * (0.5 - compress_ring * 0.15));
                draw_set_color(compress_ring == 0 ? compress_hi : compress_col);
                _draw_vfx_ellipse_arc(compress_cx, compress_cy, compress_r, compress_r * 0.72,
                    205 + compress_ring * 38, 495 + compress_ring * 22, 1.8 - compress_ring * 0.35);
            }
            for (var compress_spark = 0; compress_spark < 7; compress_spark++)
            {
                var compress_a = compress_spark * 51 + compress_p * 240;
                var compress_r = lerp(59, 14, compress_p) + (compress_spark mod 2) * 7;
                var compress_sx = compress_cx + lengthdir_x(compress_r, compress_a);
                var compress_sy = compress_cy + lengthdir_y(compress_r * 0.7, compress_a);
                draw_set_alpha(alpha * (1 - compress_fade) * 0.85);
                draw_set_color(compress_spark mod 3 == 0 ? c_white : compress_hi);
                draw_line_width(compress_sx - 3, compress_sy, compress_sx + 3, compress_sy, 1.4);
                draw_line_width(compress_sx, compress_sy - 3, compress_sx, compress_sy + 3, 1.4);
            }

            // 两枚倒计时刻痕悬在晶核上方，提示延迟两回合兑现。
            for (var compress_tick = 0; compress_tick < 2; compress_tick++)
            {
                var compress_mark_x = compress_cx - 12 + compress_tick * 24;
                draw_set_alpha(alpha * (1 - compress_fade) * 0.9);
                draw_set_color(compress_tick == 0 ? make_color_rgb(195, 175, 255) : make_color_rgb(235, 225, 255));
                draw_line_width(compress_mark_x - 4, compress_cy - 61, compress_mark_x + 4, compress_cy - 61, 2);
                draw_line_width(compress_mark_x, compress_cy - 66, compress_mark_x, compress_cy - 56, 2);
            }
        }
        break;

        case "compress_release":
        {
            // 压缩倒计时归零：金色封印碎裂，强化卡牌从棱晶核心中解封。
            var release_p = clamp(t, 0, 1);
            var release_fade = clamp((release_p - 0.82) / 0.18, 0, 1);
            var release_cx = fx.tx;
            var release_cy = fx.ty - 24;
            var release_expand = release_p * release_p * (3 - 2 * release_p);
            var release_gold = make_color_rgb(255, 190, 62);
            var release_white = make_color_rgb(255, 249, 218);
            var release_amber = make_color_rgb(201, 112, 31);
            var release_purple = make_color_rgb(150, 116, 205);

            // 核心先收紧成一点，再向外爆开成多层金色棱晶光环。
            var release_core = lerp(4, 24, release_expand);
            draw_set_alpha(alpha * (1 - release_fade) * 0.22);
            draw_set_color(release_gold);
            draw_circle(release_cx, release_cy, release_core * 2.4, false);
            draw_set_alpha(alpha * (1 - release_fade) * 0.95);
            draw_set_color(release_white);
            draw_circle(release_cx, release_cy, release_core * 0.62, false);
            draw_set_color(release_gold);
            draw_circle(release_cx, release_cy, release_core, true);

            // 三层不完整的金色环刃，彼此错开角度与扩散速度。
            for (var release_ring = 0; release_ring < 3; release_ring++)
            {
                var release_r = lerp(8 + release_ring * 5, 82 + release_ring * 23, release_expand);
                var release_a = release_p * (release_ring mod 2 == 0 ? 110 : -85) + release_ring * 37;
                draw_set_alpha(alpha * (1 - release_fade) * (0.82 - release_ring * 0.17));
                draw_set_color(release_ring == 1 ? release_white : release_gold);
                _draw_vfx_ellipse_arc(release_cx, release_cy, release_r, release_r * 0.68,
                    24 + release_a, 246 + release_a, 2.8 - release_ring * 0.55);
            }

            // 八道长短不一的棱晶射线，金白主光与琥珀副光交错。
            for (var release_ray = 0; release_ray < 12; release_ray++)
            {
                var release_angle = release_ray * 30 + (release_ray mod 2) * 7;
                var release_inner = lerp(10, 37, release_expand);
                var release_outer = lerp(26, 118 + (release_ray mod 3) * 22, release_expand);
                var release_x1 = release_cx + lengthdir_x(release_inner, release_angle);
                var release_y1 = release_cy + lengthdir_y(release_inner * 0.7, release_angle);
                var release_x2 = release_cx + lengthdir_x(release_outer, release_angle);
                var release_y2 = release_cy + lengthdir_y(release_outer * 0.7, release_angle);
                draw_set_alpha(alpha * (1 - release_fade) * (release_ray mod 3 == 0 ? 0.92 : 0.62));
                draw_set_color(release_ray mod 3 == 0 ? release_white : release_gold);
                draw_line_width(release_x1, release_y1, release_x2, release_y2,
                    release_ray mod 3 == 0 ? 3.4 : 1.8);
                draw_set_color(release_amber);
                draw_line_width(release_x1, release_y1, release_x2, release_y2, 0.8);
            }

            // 棱晶封印的碎片向外翻飞，碎片形状与方向各不相同。
            for (var release_shard = 0; release_shard < 9; release_shard++)
            {
                var release_sa = release_shard * 40 + release_p * (130 + release_shard * 5);
                var release_sr = lerp(18, 96 + (release_shard mod 4) * 12, release_expand);
                var release_sx = release_cx + lengthdir_x(release_sr, release_sa);
                var release_sy = release_cy + lengthdir_y(release_sr * 0.7, release_sa);
                var release_len = 4 + (release_shard mod 3) * 2;
                draw_set_alpha(alpha * (1 - release_fade) * 0.86);
                draw_set_color(release_shard mod 3 == 0 ? release_white : release_gold);
                draw_line_width(release_sx - release_len, release_sy + release_len,
                    release_sx + release_len, release_sy - release_len, 2.1);
                draw_line_width(release_sx - 2, release_sy - release_len,
                    release_sx + 3, release_sy + release_len, 1.2);
            }

            // 两枚倒计时刻痕在爆发瞬间翻转成双翼状金色符文。
            for (var release_mark = 0; release_mark < 2; release_mark++)
            {
                var release_mx = release_cx + (release_mark == 0 ? -19 : 19);
                var release_my = release_cy - 54 - release_expand * 13;
                draw_set_alpha(alpha * (1 - release_fade) * 0.92);
                draw_set_color(release_mark == 0 ? release_white : release_gold);
                draw_line_width(release_mx, release_my - 10, release_mx - 7, release_my, 2.5);
                draw_line_width(release_mx - 7, release_my, release_mx, release_my + 7, 2.5);
                draw_line_width(release_mx, release_my + 7, release_mx + 7, release_my, 2.5);
                draw_line_width(release_mx + 7, release_my, release_mx, release_my - 10, 2.5);
                draw_set_color(release_purple);
                draw_line_width(release_mx - 3, release_my - 2, release_mx + 3, release_my + 2, 1.1);
            }
        }
        break;

        case "countdown_magic":
        {
            // 倒计时法术：数道不规则的紫蓝色流光向眉心盘旋，末端化作微小星屑。
            var clock_p = clamp(t, 0, 1);
            var clock_fade = clamp((clock_p - 0.8) / 0.2, 0, 1);
            var clock_cx = fx.tx;
            var clock_cy = fx.ty - 26;
            for (var clock_i = 0; clock_i < 4; clock_i++)
            {
                var clock_base = clock_i * 90 + clock_p * 210;
                var clock_prev_x = clock_cx + lengthdir_x(78, clock_base);
                var clock_prev_y = clock_cy + lengthdir_y(42, clock_base);
                for (var clock_j = 1; clock_j <= 9; clock_j++)
                {
                    var clock_u = clock_j / 9;
                    var clock_a = clock_base + clock_u * 82;
                    var clock_r = lerp(78, 8, clock_u);
                    var clock_x = clock_cx + lengthdir_x(clock_r, clock_a);
                    var clock_y = clock_cy + lengthdir_y(clock_r * 0.55, clock_a)
                        + sin(clock_u * pi) * (clock_i mod 2 == 0 ? -9 : 9);
                    draw_set_alpha(alpha * (1 - clock_fade) * (0.18 + 0.62 * sin(clock_u * pi)));
                    draw_set_color(clock_i mod 2 == 0 ? make_color_rgb(135, 155, 245) : make_color_rgb(205, 175, 255));
                    draw_line_width(clock_prev_x, clock_prev_y, clock_x, clock_y, 5 * (1 - clock_u) + 0.7);
                    clock_prev_x = clock_x;
                    clock_prev_y = clock_y;
                }
                draw_set_alpha(alpha * (1 - clock_fade) * 0.9);
                draw_set_color(c_white);
                draw_circle(clock_prev_x, clock_prev_y, 2.5 + sin(t * 18 + clock_i) * 1.2, false);
            }
            draw_set_alpha(alpha * (1 - clock_fade) * 0.75);
            draw_set_color(make_color_rgb(180, 195, 255));
            draw_circle(clock_cx, clock_cy, 5 + sin(t * 20) * 2, false);
        }
        break;

        case "hearth_light":
        {
            // 明焰与烛火：多层火舌交错摇曳，火星沿热流上升，中心保持近白色高温。
            var hearth_p = clamp(t, 0, 1);
            var hearth_fade = clamp((hearth_p - 0.78) / 0.22, 0, 1);
            var hearth_x = fx.tx + 30;
            var hearth_y = fx.ty - 24;
            var hearth_breathe = sin(t * 19) * 3;
            draw_set_alpha(alpha * (1 - hearth_fade) * 0.16);
            draw_set_color(make_color_rgb(255, 115, 35));
            draw_circle(hearth_x, hearth_y + 4, 29 + hearth_breathe, false);
            for (var hearth_i = 0; hearth_i < 5; hearth_i++)
            {
                var hearth_side = hearth_i - 2;
                var hearth_base_x = hearth_x + hearth_side * 6;
                var hearth_height = 24 + (hearth_i mod 3) * 9;
                var hearth_sway = sin(t * 21 + hearth_i * 1.7) * (4 + abs(hearth_side));
                var hearth_prev_x = hearth_base_x;
                var hearth_prev_y = hearth_y + 17;
                for (var hearth_j = 1; hearth_j <= 6; hearth_j++)
                {
                    var hearth_u = hearth_j / 6;
                    var hearth_next_x = hearth_base_x + hearth_sway * hearth_u
                        + sin(hearth_u * pi) * hearth_side * 3;
                    var hearth_next_y = hearth_y + 17 - hearth_height * hearth_u;
                    draw_set_alpha(alpha * (1 - hearth_fade) * (0.2 + 0.7 * (1 - hearth_u)));
                    draw_set_color(hearth_i mod 2 == 0 ? make_color_rgb(255, 105, 35) : make_color_rgb(255, 185, 70));
                    draw_line_width(hearth_prev_x, hearth_prev_y, hearth_next_x, hearth_next_y,
                        (7 - hearth_u * 6) * (1 - hearth_u * 0.45));
                    hearth_prev_x = hearth_next_x;
                    hearth_prev_y = hearth_next_y;
                }
            }
            draw_set_alpha(alpha * (1 - hearth_fade) * 0.95);
            draw_set_color(make_color_rgb(255, 225, 150));
            draw_circle(hearth_x, hearth_y + 8, 5 + sin(t * 25) * 1.5, false);
            for (var hearth_k = 0; hearth_k < 9; hearth_k++)
            {
                var hearth_a = hearth_k * 40 + t * 65;
                var hearth_r = 17 + (hearth_k mod 3) * 8;
                var hearth_sx = hearth_x + lengthdir_x(hearth_r, hearth_a);
                var hearth_sy = hearth_y + 12 - ((t * 34 + hearth_k * 13) mod 48);
                draw_set_alpha(alpha * (1 - hearth_fade) * 0.8);
                draw_set_color(hearth_k mod 2 == 0 ? make_color_rgb(255, 205, 105) : make_color_rgb(255, 245, 205));
                draw_circle(hearth_sx, hearth_sy, 1.3 + (hearth_k mod 3), false);
            }
        }
        break;

        case "homeward_flame":
        {
            // 明焰照归途：暖金灯火沿弯曲轨迹逐盏点亮。
            var home_p = clamp(t, 0, 1);
            var home_fade = clamp((home_p - 0.82) / 0.18, 0, 1);
            var home_cx = fx.tx + 18;
            var home_cy = fx.ty - 18;
            for (var home_i = 0; home_i < 7; home_i++)
            {
                var home_u = home_i / 6;
                var home_x = home_cx - 112 + home_u * 224;
                var home_y = home_cy + 30 + sin(home_u * pi * 2 + home_p * 5) * 15;
                var home_on = clamp((home_p * 1.35 - home_u * 0.72) * 5, 0, 1);
                var home_size = 3.5 + (home_i mod 3) * 1.2;
                draw_set_alpha(alpha * (1 - home_fade) * home_on * 0.22);
                draw_set_color(make_color_rgb(255, 174, 65));
                draw_circle(home_x, home_y, home_size * 3.2, false);
                draw_set_alpha(alpha * (1 - home_fade) * home_on * 0.9);
                draw_set_color(home_i mod 2 == 0 ? make_color_rgb(255, 226, 151) : make_color_rgb(255, 188, 91));
                draw_circle(home_x, home_y, home_size, false);
                draw_set_color(c_white);
                draw_circle(home_x, home_y - home_size * 0.35, home_size * 0.32, false);
            }
            for (var home_seg = 0; home_seg < 12; home_seg++)
            {
                var home_u1 = home_seg / 12;
                var home_u2 = (home_seg + 1) / 12;
                var home_x1 = home_cx - 124 + home_u1 * 248;
                var home_x2 = home_cx - 124 + home_u2 * 248;
                var home_y1 = home_cy + 49 + sin(home_u1 * pi * 2 + home_p * 5) * 15;
                var home_y2 = home_cy + 49 + sin(home_u2 * pi * 2 + home_p * 5) * 15;
                draw_set_alpha(alpha * (1 - home_fade) * 0.42);
                draw_set_color(make_color_rgb(255, 193, 104));
                draw_line_width(home_x1, home_y1, home_x2, home_y2, 2.2);
            }
        }
        break;

        case "candle_flame":
        {
            // 烛火：一支安静燃烧的烛芯，蜡泪与细窄护焰光晕。
            var candle_p = clamp(t, 0, 1);
            var candle_fade = clamp((candle_p - 0.82) / 0.18, 0, 1);
            var candle_x = fx.tx + 36;
            var candle_y = fx.ty + 28;
            var candle_wobble = sin(candle_p * 24) * 2.8;
            draw_set_alpha(alpha * (1 - candle_fade) * 0.16);
            draw_set_color(make_color_rgb(255, 211, 128));
            draw_circle(candle_x, candle_y - 28, 30 + sin(candle_p * 14) * 2, false);
            draw_set_alpha(alpha * (1 - candle_fade) * 0.9);
            draw_set_color(make_color_rgb(238, 218, 177));
            draw_rectangle(candle_x - 11, candle_y - 12, candle_x + 11, candle_y + 34, false);
            draw_set_color(make_color_rgb(255, 242, 211));
            draw_line_width(candle_x - 11, candle_y - 4, candle_x - 14, candle_y + 13, 3.2);
            draw_line_width(candle_x + 10, candle_y + 3, candle_x + 13, candle_y + 18, 3.2);
            draw_set_color(make_color_rgb(105, 77, 52));
            draw_line_width(candle_x, candle_y - 12, candle_x + candle_wobble * 0.25, candle_y - 22, 2.5);
            draw_set_alpha(alpha * (1 - candle_fade) * 0.78);
            draw_set_color(make_color_rgb(255, 133, 42));
            draw_line_width(candle_x, candle_y - 22, candle_x + candle_wobble * 1.4, candle_y - 52, 11);
            draw_set_color(make_color_rgb(255, 207, 91));
            draw_line_width(candle_x + candle_wobble * 0.35, candle_y - 25, candle_x + candle_wobble * 0.8, candle_y - 49, 5.5);
            draw_set_color(c_white);
            draw_circle(candle_x + candle_wobble * 0.5, candle_y - 27, 3.8, false);
            for (var candle_i = 0; candle_i < 6; candle_i++)
            {
                var candle_u = (candle_p * 1.8 + candle_i / 6) mod 1;
                var candle_dx = sin(candle_u * 9 + candle_i) * (5 + candle_i);
                var candle_dy = candle_y - 54 - candle_u * 62;
                draw_set_alpha(alpha * (1 - candle_fade) * (1 - candle_u) * 0.75);
                draw_set_color(candle_i mod 2 == 0 ? make_color_rgb(255, 222, 156) : c_white);
                draw_circle(candle_x + candle_dx, candle_dy, 2.4 + (candle_i mod 2) * 0.8, false);
            }
        }
        break;

        case "star_spark":
        {
            // 星星之火：一点星核向外迸发四角星芒，随后化作治愈光屑。
            var spark_p = clamp(t, 0, 1);
            var spark_fade = clamp((spark_p - 0.78) / 0.22, 0, 1);
            var spark_x = fx.tx + 24;
            var spark_y = fx.ty - 22;
            var spark_burst = sin(spark_p * pi);
            draw_set_alpha(alpha * (1 - spark_fade) * 0.18);
            draw_set_color(make_color_rgb(255, 220, 126));
            draw_circle(spark_x, spark_y, 13 + spark_burst * 25, false);
            for (var spark_i = 0; spark_i < 8; spark_i++)
            {
                var spark_a = spark_i * 45 + (spark_i mod 2) * 12;
                var spark_inner = 8 + spark_burst * 8;
                var spark_outer = 24 + spark_burst * 64 + (spark_i mod 3) * 8;
                var spark_x1 = spark_x + lengthdir_x(spark_inner, spark_a + spark_p * 18);
                var spark_y1 = spark_y + lengthdir_y(spark_inner, spark_a + spark_p * 18);
                var spark_x2 = spark_x + lengthdir_x(spark_outer, spark_a + spark_p * 18);
                var spark_y2 = spark_y + lengthdir_y(spark_outer, spark_a + spark_p * 18);
                draw_set_alpha(alpha * (1 - spark_fade) * (0.25 + spark_burst * 0.65));
                draw_set_color(spark_i mod 2 == 0 ? make_color_rgb(255, 190, 76) : make_color_rgb(255, 238, 177));
                draw_line_width(spark_x1, spark_y1, spark_x2, spark_y2, spark_i mod 2 == 0 ? 2.4 : 1.3);
                draw_circle(spark_x2, spark_y2, 1.5 + spark_burst * 1.5, false);
            }
            for (var spark_j = 0; spark_j < 4; spark_j++)
            {
                var spark_a2 = spark_j * 90 + spark_p * 110;
                var spark_r2 = 18 + spark_p * 38;
                var spark_px = spark_x + lengthdir_x(spark_r2, spark_a2);
                var spark_py = spark_y + lengthdir_y(spark_r2 * 0.62, spark_a2) + spark_p * 16;
                draw_set_alpha(alpha * (1 - spark_fade) * 0.72);
                draw_set_color(make_color_rgb(255, 222, 143));
                draw_circle(spark_px, spark_py, 2.2 + (spark_j mod 2), false);
                draw_set_color(c_white);
                draw_circle(spark_px, spark_py, 0.9, false);
            }
            draw_set_alpha(alpha * (1 - spark_fade) * 0.95);
            draw_set_color(c_white);
            draw_circle(spark_x, spark_y, 3 + spark_burst * 3, false);
        }
        break;

        case "spell_echo":
        {
            // 法术回响：施法残影分裂成错位的符文碎片，随后沿弧线向外荡开。
            var echo_p = clamp(t, 0, 1);
            var echo_fade = 1 - echo_p;
            var echo_cx = fx.tx;
            var echo_cy = fx.ty - 18;
            var echo_cols = [make_color_rgb(115, 175, 245), make_color_rgb(185, 155, 250),
                make_color_rgb(225, 215, 255), make_color_rgb(120, 220, 225)];

            // 三段不闭合的回响弧，每段有不同半径与旋转方向。
            for (var echo_arc = 0; echo_arc < 3; echo_arc++)
            {
                var echo_start = echo_arc * 113 + t * (echo_arc == 1 ? -34 : 48);
                var echo_r = 22 + echo_p * (55 + echo_arc * 13);
                var echo_prev_x = echo_cx + lengthdir_x(echo_r, echo_start);
                var echo_prev_y = echo_cy + lengthdir_y(echo_r * 0.56, echo_start);
                for (var echo_seg = 1; echo_seg <= 8; echo_seg++)
                {
                    var echo_u = echo_seg / 8;
                    var echo_a = echo_start + echo_u * (58 + echo_arc * 9);
                    var echo_rr = echo_r + sin(echo_u * pi) * (5 + echo_arc);
                    var echo_x = echo_cx + lengthdir_x(echo_rr, echo_a);
                    var echo_y = echo_cy + lengthdir_y(echo_rr * 0.56, echo_a);
                    draw_set_alpha(alpha * echo_fade * (0.16 + 0.5 * sin(echo_u * pi)));
                    draw_set_color(echo_cols[echo_arc]);
                    draw_line_width(echo_prev_x, echo_prev_y, echo_x, echo_y, 3.2 - echo_u * 1.8);
                    echo_prev_x = echo_x;
                    echo_prev_y = echo_y;
                }
            }

            // 断裂符文：短横、斜钩与菱形亮点，不使用整齐的圆形光环。
            for (var echo_mark = 0; echo_mark < 7; echo_mark++)
            {
                var echo_a = echo_mark * 51 + t * (echo_mark mod 2 == 0 ? 62 : -47);
                var echo_d = 30 + echo_p * 52 + (echo_mark mod 3) * 7;
                var echo_x = echo_cx + lengthdir_x(echo_d, echo_a);
                var echo_y = echo_cy + lengthdir_y(echo_d * 0.58, echo_a);
                var echo_spin = echo_a + 90 + (echo_mark mod 2) * 35;
                draw_set_alpha(alpha * echo_fade * 0.78);
                draw_set_color(echo_cols[(echo_mark + 1) mod 4]);
                draw_line_width(echo_x, echo_y,
                    echo_x + lengthdir_x(7 + (echo_mark mod 3) * 2, echo_spin),
                    echo_y + lengthdir_y(5 + (echo_mark mod 2) * 2, echo_spin), 1.8);
                draw_set_color(c_white);
                draw_circle(echo_x, echo_y, 1.3 + (echo_mark mod 2) * 0.7, false);
            }

            // 中心残影短暂分成两层，第二层稍微偏移，形成“回声”。
            draw_set_alpha(alpha * echo_fade * 0.32);
            draw_set_color(make_color_rgb(125, 175, 250));
            draw_circle(echo_cx - 5 * echo_p, echo_cy + 2, 8 + echo_p * 8, false);
            draw_set_alpha(alpha * echo_fade * 0.72);
            draw_set_color(make_color_rgb(225, 215, 255));
            draw_circle(echo_cx + 4 * echo_p, echo_cy - 2, 4 + echo_p * 3, false);
        }
        break;

        case "focus_aura":
        {
            // 专注：散落的金白色光丝逐渐收束到眉心，避免机械圆环。
            var focus_p = clamp(t, 0, 1);
            var focus_fade = clamp((focus_p - 0.78) / 0.22, 0, 1);
            var focus_cx = fx.tx;
            var focus_cy = fx.ty - 48;
            for (var focus_i = 0; focus_i < 7; focus_i++)
            {
                var focus_a = focus_i * 51 + focus_p * 34;
                var focus_prev_x = focus_cx + lengthdir_x(116, focus_a);
                var focus_prev_y = focus_cy + lengthdir_y(72, focus_a);
                for (var focus_j = 1; focus_j <= 7; focus_j++)
                {
                    var focus_u = focus_j / 7;
                    var focus_r = lerp(116, 7, focus_p * 0.55 + focus_u * 0.45);
                    var focus_curve_a = focus_a + focus_u * 26;
                    var focus_x = focus_cx + lengthdir_x(focus_r, focus_curve_a);
                    var focus_y = focus_cy + lengthdir_y(focus_r * 0.58, focus_curve_a)
                        + sin(focus_u * pi) * 7;
                    draw_set_alpha(alpha * (1 - focus_fade) * (0.12 + 0.5 * sin(focus_u * pi)));
                    draw_set_color(focus_i mod 2 == 0 ? make_color_rgb(255, 220, 145) : make_color_rgb(190, 225, 255));
                    draw_line_width(focus_prev_x, focus_prev_y, focus_x, focus_y, 6.2 * (1 - focus_u) + 1.2);
                    focus_prev_x = focus_x;
                    focus_prev_y = focus_y;
                }
                draw_set_alpha(alpha * (1 - focus_fade) * 0.85);
                draw_set_color(c_white);
                draw_circle(focus_prev_x, focus_prev_y, 4.0, false);
            }
            draw_set_alpha(alpha * (1 - focus_fade) * 0.9);
            draw_set_color(make_color_rgb(255, 225, 165));
            draw_circle(focus_cx, focus_cy, 8 + sin(t * 22) * 3, false);
        }
        break;

        case "star_orbit":
        {
            // 星象：两道倾斜星轨交错运行，星点带有四向星芒与细碎尾迹。
            var star_p = clamp(t, 0, 1);
            var star_fade = clamp((star_p - 0.78) / 0.22, 0, 1);
            var star_cx = fx.tx;
            var star_cy = fx.ty - 26;
            for (var star_ring = 0; star_ring < 2; star_ring++)
            {
                var star_prev_x = star_cx + lengthdir_x(112, star_p * 55 + star_ring * 90);
                var star_prev_y = star_cy + lengthdir_y(54, star_p * 55 + star_ring * 90);
                for (var star_seg = 1; star_seg <= 20; star_seg++)
                {
                    var star_u = star_seg / 20;
                    var star_a = star_p * 55 + star_ring * 90 + star_u * 360;
                    var star_x = star_cx + lengthdir_x(112, star_a);
                    var star_y = star_cy + lengthdir_y(54, star_a);
                    draw_set_alpha(alpha * (1 - star_fade) * (0.08 + 0.22 * sin(star_u * pi)));
                    draw_set_color(star_ring == 0 ? make_color_rgb(105, 165, 255) : make_color_rgb(195, 165, 255));
                    draw_line_width(star_prev_x, star_prev_y, star_x, star_y, 2.6);
                    star_prev_x = star_x;
                    star_prev_y = star_y;
                }
            }
            for (var star_i = 0; star_i < 7; star_i++)
            {
                var star_a = star_i * 51.4 + star_p * (star_i mod 2 == 0 ? 75 : -58);
                var star_x = star_cx + lengthdir_x(76, star_a);
                var star_y = star_cy + lengthdir_y(31, star_a);
                var star_bright = 0.55 + 0.35 * sin(t * 17 + star_i * 2);
                draw_set_alpha(alpha * (1 - star_fade) * star_bright);
                draw_set_color(make_color_rgb(125, 185, 255));
                draw_circle(star_x, star_y, 8.5, false);
                draw_set_color(c_white);
                draw_circle(star_x, star_y, 3.8, false);
                draw_line_width(star_x - 13, star_y, star_x + 13, star_y, 2.1);
                draw_line_width(star_x, star_y - 13, star_x, star_y + 13, 2.1);
                draw_set_alpha(alpha * (1 - star_fade) * 0.5);
                draw_set_color(make_color_rgb(190, 215, 255));
                draw_line_width(star_x - lengthdir_x(13, star_a + 90), star_y - lengthdir_y(7, star_a + 90),
                    star_x - lengthdir_x(25, star_a + 90), star_y - lengthdir_y(13, star_a + 90), 1.5);
            }
            draw_set_alpha(alpha * (1 - star_fade) * 0.9);
            draw_set_color(c_white);
            draw_circle(star_cx, star_cy, 3 + sin(t * 20) * 1.5, false);
        }
        break;

        case "starfire":
        {
            // 星火照彻永夜：中心星核明灭，四道长星芒与短促碎芒交错绽开。
            var starfire_p = clamp(t, 0, 1);
            var starfire_fade = clamp((starfire_p - 0.82) / 0.18, 0, 1);
            var starfire_x = fx.tx;
            var starfire_y = fx.ty - 76;
            var starfire_r = 8 + sin(t * 22) * 2 + starfire_p * 5;
            draw_set_alpha(alpha * (1 - starfire_fade) * 0.12);
            draw_set_color(make_color_rgb(95, 145, 255));
            draw_circle(starfire_x, starfire_y, 52 + sin(t * 11) * 5, false);
            for (var starfire_i = 0; starfire_i < 4; starfire_i++)
            {
                var starfire_a = starfire_i * 90 + 18;
                var starfire_len = 42 + starfire_p * 25 + sin(t * 13 + starfire_i) * 4;
                draw_set_alpha(alpha * (1 - starfire_fade) * 0.65);
                draw_set_color(make_color_rgb(120, 175, 255));
                draw_line_width(starfire_x + lengthdir_x(5, starfire_a),
                    starfire_y + lengthdir_y(5, starfire_a),
                    starfire_x + lengthdir_x(starfire_len, starfire_a),
                    starfire_y + lengthdir_y(starfire_len, starfire_a), 3);
                draw_set_alpha(alpha * (1 - starfire_fade) * 0.9);
                draw_set_color(make_color_rgb(220, 235, 255));
                draw_line_width(starfire_x + lengthdir_x(8, starfire_a),
                    starfire_y + lengthdir_y(8, starfire_a),
                    starfire_x + lengthdir_x(starfire_len * 0.72, starfire_a),
                    starfire_y + lengthdir_y(starfire_len * 0.72, starfire_a), 1);
            }
            for (var starfire_j = 0; starfire_j < 12; starfire_j++)
            {
                var starfire_b = starfire_j * 30 + 15;
                var starfire_inner = 17 + (starfire_j mod 3) * 3;
                var starfire_outer = starfire_inner + 8 + (starfire_j mod 2) * 7;
                draw_set_alpha(alpha * (1 - starfire_fade) * 0.55);
                draw_set_color(make_color_rgb(165, 205, 255));
                draw_line_width(starfire_x + lengthdir_x(starfire_inner, starfire_b),
                    starfire_y + lengthdir_y(starfire_inner, starfire_b),
                    starfire_x + lengthdir_x(starfire_outer, starfire_b),
                    starfire_y + lengthdir_y(starfire_outer, starfire_b), 1.4);
            }
            draw_set_alpha(alpha * (1 - starfire_fade) * 0.95);
            draw_set_color(make_color_rgb(115, 165, 255));
            draw_circle(starfire_x, starfire_y, starfire_r + 5, false);
            draw_set_color(make_color_rgb(225, 240, 255));
            draw_circle(starfire_x, starfire_y, starfire_r * 0.55, false);
            draw_set_color(c_white);
            draw_circle(starfire_x, starfire_y, 2.5, false);
        }
        break;

        case "tomorrow_vision":
        {
            // 描绘下一场明天：星光在角色周围铺开一道由暗至明的弧形天际线。
            var vision_p = clamp(t, 0, 1);
            var vision_fade = clamp((vision_p - 0.8) / 0.2, 0, 1);
            var vision_r = 42 + vision_p * 132;
            draw_set_alpha(alpha * (1 - vision_fade) * 0.35);
            draw_set_color(make_color_rgb(90, 135, 220));
            draw_circle(fx.tx, fx.ty - 8, vision_r, true);
            draw_set_alpha(alpha * (1 - vision_fade) * 0.75);
            draw_set_color(make_color_rgb(180, 210, 255));
            draw_line_width(fx.tx - vision_r, fx.ty + 18,
                fx.tx, fx.ty - 48 - vision_p * 22, 2);
            draw_line_width(fx.tx, fx.ty - 48 - vision_p * 22,
                fx.tx + vision_r, fx.ty + 18, 2);
            for (var vision_i = 0; vision_i < 7; vision_i++)
            {
                var vision_x = fx.tx - vision_r + vision_i * (vision_r * 2 / 6);
                var vision_y = fx.ty + 10 - abs(vision_x - fx.tx) * 0.38;
                draw_set_alpha(alpha * (1 - vision_fade) * 0.85);
                draw_set_color(c_white);
                draw_circle(vision_x, vision_y, 2.5, false);
            }
        }
        break;

        case "element_summon":
        {
            // 元素共鸣：火、水、风、土四种元素以各自的形态稳定共鸣，
            // 不再使用四道闪电状光束。四枚元素灵相绕上半身缓慢运行。
            var elem_p = clamp(t, 0, 1);
            var elem_fade = 1 - clamp((elem_p - 0.80) / 0.20, 0, 1);
            var elem_cx = fx.tx;
            var elem_cy = fx.ty - 112;
            var elem_orbit = elem_p * 112;

            for (var elem_i = 0; elem_i < 4; elem_i++)
            {
                var elem_a = elem_i * 90 + elem_orbit;
                var elem_r_x = 92 + sin(elem_p * 360 + elem_i * 83) * 5;
                var elem_r_y = 49 + cos(elem_p * 360 + elem_i * 71) * 4;
                var elem_x = elem_cx + lengthdir_x(elem_r_x, elem_a);
                var elem_y = elem_cy + lengthdir_y(elem_r_y, elem_a);
                var elem_bob = sin(elem_p * 540 + elem_i * 97) * 4;
                elem_y += elem_bob;

                // 共鸣轨迹只保留局部细弧，避免形成四条直线或闪电。
                var elem_prev_x = elem_cx + lengthdir_x(elem_r_x, elem_a - 19);
                var elem_prev_y = elem_cy + lengthdir_y(elem_r_y, elem_a - 19);
                for (var elem_seg = 1; elem_seg <= 5; elem_seg++)
                {
                    var elem_u = elem_seg / 5;
                    var elem_ta = elem_a - 19 + elem_u * 19;
                    var elem_ax = elem_cx + lengthdir_x(elem_r_x, elem_ta);
                    var elem_ay = elem_cy + lengthdir_y(elem_r_y, elem_ta);
                    draw_set_alpha(alpha * elem_fade * 0.22);
                    draw_set_color(make_color_rgb(155, 190, 205));
                    draw_line_width(elem_prev_x, elem_prev_y, elem_ax, elem_ay, 1.1);
                    elem_prev_x = elem_ax;
                    elem_prev_y = elem_ay;
                }

                switch (elem_i)
                {
                    case 0:
                    {
                        // 火：上扬的双层焰瓣，尖端偏转，中心留白。
                        draw_set_alpha(alpha * elem_fade * 0.82);
                        draw_set_color(make_color_rgb(238, 111, 48));
                        draw_triangle(elem_x - 12, elem_y + 13,
                            elem_x + 1, elem_y - 20, elem_x + 13, elem_y + 12, false);
                        draw_set_color(make_color_rgb(255, 193, 91));
                        draw_triangle(elem_x - 5, elem_y + 8,
                            elem_x + 2, elem_y - 10, elem_x + 8, elem_y + 8, false);
                        draw_set_color(make_color_rgb(255, 239, 190));
                        draw_line_width(elem_x - 1, elem_y + 7, elem_x + 3, elem_y - 6, 1.4);
                    }
                    break;

                    case 1:
                    {
                        // 水：圆润水滴轮廓与内部流线，不使用尖锐折线。
                        draw_set_alpha(alpha * elem_fade * 0.78);
                        draw_set_color(make_color_rgb(76, 174, 218));
                        draw_line_width(elem_x, elem_y - 19, elem_x - 13, elem_y + 1, 2.8);
                        draw_line_width(elem_x - 13, elem_y + 1, elem_x - 8, elem_y + 13, 2.8);
                        draw_line_width(elem_x - 8, elem_y + 13, elem_x + 7, elem_y + 13, 2.8);
                        draw_line_width(elem_x + 7, elem_y + 13, elem_x + 13, elem_y + 1, 2.8);
                        draw_line_width(elem_x + 13, elem_y + 1, elem_x, elem_y - 19, 2.8);
                        draw_set_color(make_color_rgb(205, 241, 250));
                        draw_line_width(elem_x - 6, elem_y + 4, elem_x - 1, elem_y + 9, 1.6);
                    }
                    break;

                    case 2:
                    {
                        // 风：一根弯曲羽轴，三道不对称羽枝，轮廓轻而明确。
                        draw_set_alpha(alpha * elem_fade * 0.82);
                        draw_set_color(make_color_rgb(104, 197, 180));
                        draw_line_width(elem_x - 14, elem_y + 12, elem_x + 13, elem_y - 13, 3.0);
                        draw_line_width(elem_x - 5, elem_y + 4, elem_x - 13, elem_y - 3, 2.0);
                        draw_line_width(elem_x + 1, elem_y - 2, elem_x - 5, elem_y - 12, 2.0);
                        draw_line_width(elem_x + 6, elem_y - 7, elem_x + 1, elem_y - 17, 1.8);
                        draw_set_color(make_color_rgb(218, 249, 225));
                        draw_line_width(elem_x - 11, elem_y + 10, elem_x + 11, elem_y - 11, 1.0);
                    }
                    break;

                    case 3:
                    {
                        // 土：厚实晶簇，主晶与侧面切面分明。
                        draw_set_alpha(alpha * elem_fade * 0.84);
                        draw_set_color(make_color_rgb(153, 125, 91));
                        draw_triangle(elem_x, elem_y - 19, elem_x - 13, elem_y + 12,
                            elem_x + 12, elem_y + 10, false);
                        draw_set_color(make_color_rgb(213, 184, 133));
                        draw_triangle(elem_x, elem_y - 13, elem_x - 4, elem_y + 7,
                            elem_x + 7, elem_y + 5, false);
                        draw_set_color(make_color_rgb(246, 224, 181));
                        draw_line_width(elem_x, elem_y - 15, elem_x + 1, elem_y + 7, 1.2);
                    }
                    break;
                }

                // 每种元素只留一颗小型核心光，不堆叠成闪电团。
                draw_set_alpha(alpha * elem_fade * 0.9);
                draw_set_color(c_white);
                draw_circle(elem_x, elem_y + 1, 1.8, false);
            }

            // 四种元素在胸前交汇出一枚克制的共鸣印记。
            draw_set_alpha(alpha * elem_fade * 0.38);
            draw_set_color(make_color_rgb(205, 221, 225));
            draw_circle(elem_cx, elem_cy, 19 + sin(elem_p * 720) * 2, true);
            draw_set_alpha(alpha * elem_fade * 0.78);
            draw_set_color(c_white);
            draw_circle(elem_cx, elem_cy, 3.2, false);
        }
        break;

        case "element_command":
        {
            // 号令元素：大型召唤仪式。四方元素柱落下，环形符文阵逐层展开，
            // 四股不同质感的元素流围绕角色盘旋，最后汇成受其号令的核心。
            var cmd_p = clamp(t, 0, 1);
            var cmd_fade = clamp((cmd_p - 0.78) / 0.22, 0, 1);
            var cmd_cx = fx.tx;
            var cmd_cy = fx.ty - 18;
            var cmd_expand = clamp(cmd_p / 0.34, 0, 1);
            var cmd_cols = [make_color_rgb(255, 116, 54), make_color_rgb(85, 190, 245),
                make_color_rgb(155, 218, 125), make_color_rgb(183, 145, 245)];
            var cmd_light = [make_color_rgb(255, 220, 145), make_color_rgb(190, 242, 255),
                make_color_rgb(225, 255, 190), make_color_rgb(235, 205, 255)];

            // 地面主仪式阵：多段不闭合圆弧，避免像简单圆圈。
            for (var cmd_ring = 0; cmd_ring < 4; cmd_ring++)
            {
                var cmd_radius = (54 + cmd_ring * 29) * cmd_expand;
                var cmd_start = cmd_ring * 31 + cmd_p * (cmd_ring mod 2 == 0 ? 72 : -54);
                var cmd_prev_x = cmd_cx + lengthdir_x(cmd_radius, cmd_start);
                var cmd_prev_y = cmd_cy + lengthdir_y(cmd_radius * 0.43, cmd_start);
                for (var cmd_seg = 1; cmd_seg <= 28; cmd_seg++)
                {
                    var cmd_u = cmd_seg / 28;
                    var cmd_a = cmd_start + cmd_u * (218 + cmd_ring * 19);
                    var cmd_x = cmd_cx + lengthdir_x(cmd_radius + sin(cmd_u * pi * 4 + cmd_ring) * 3, cmd_a);
                    var cmd_y = cmd_cy + lengthdir_y(cmd_radius * 0.43, cmd_a);
                    draw_set_alpha(alpha * (1 - cmd_fade) * (0.18 + 0.16 * (cmd_ring mod 2)));
                    draw_set_color(cmd_cols[cmd_ring]);
                    draw_line_width(cmd_prev_x, cmd_prev_y, cmd_x, cmd_y, cmd_ring == 0 ? 2.8 : 1.2);
                    cmd_prev_x = cmd_x; cmd_prev_y = cmd_y;
                }
            }

            // 四根元素光柱从不同高度落向阵眼，每根有独立色层和节奏。
            for (var cmd_i = 0; cmd_i < 4; cmd_i++)
            {
                var cmd_a = cmd_i * 90 + 45 + sin(t * 8 + cmd_i) * 8;
                var cmd_r = lerp(218, 76, cmd_expand);
                var cmd_x = cmd_cx + lengthdir_x(cmd_r, cmd_a);
                var cmd_y = cmd_cy + lengthdir_y(cmd_r * 0.48, cmd_a);
                var cmd_wobble = sin(t * 15 + cmd_i * 2.1) * 13;
                draw_set_alpha(alpha * (1 - cmd_fade) * 0.16);
                draw_set_color(cmd_cols[cmd_i]);
                draw_circle(cmd_x, cmd_y - 24, 27 + sin(t * 13 + cmd_i) * 5, false);
                for (var cmd_j = 0; cmd_j < 7; cmd_j++)
                {
                    var cmd_u = cmd_j / 6;
                    var cmd_px = lerp(cmd_x + cmd_wobble, cmd_cx, cmd_u);
                    var cmd_py = lerp(cmd_y - 100 - cmd_j * 8, cmd_cy, cmd_u)
                        + sin(cmd_u * pi * 2 + t * 12 + cmd_i) * (10 + cmd_i * 2);
                    draw_set_alpha(alpha * (1 - cmd_fade) * (0.12 + 0.24 * (1 - cmd_u)));
                    draw_set_color(cmd_cols[cmd_i]);
                    draw_line_width(cmd_px, cmd_py, cmd_px + lengthdir_x(14, cmd_a + 90),
                        cmd_py + lengthdir_y(9, cmd_a + 90), 12 - cmd_u * 7);
                    draw_set_alpha(alpha * (1 - cmd_fade) * 0.55);
                    draw_set_color(cmd_light[cmd_i]);
                    draw_circle(cmd_px, cmd_py, 3.0 + (cmd_j mod 3) * 1.1, false);
                }

                // 元素各自的异形符印：火焰尖芒、水滴弧、风羽线、岩晶裂纹。
                draw_set_alpha(alpha * (1 - cmd_fade) * 0.82);
                draw_set_color(cmd_light[cmd_i]);
                draw_circle(cmd_x, cmd_y - 24, 13 + sin(t * 17 + cmd_i) * 3, true);
                draw_line_width(cmd_x - 21, cmd_y - 24, cmd_x + 21, cmd_y - 24, 3.0);
                draw_line_width(cmd_x, cmd_y - 45, cmd_x + sin(t * 9 + cmd_i) * 6, cmd_y - 3, 3.0);
            }

            // 中心号令核心：四层不同颜色的短弧交错旋转。
            for (var cmd_core = 0; cmd_core < 4; cmd_core++)
            {
                var cmd_core_a = cmd_p * (cmd_core mod 2 == 0 ? 190 : -155) + cmd_core * 90;
                var cmd_core_r = 24 + cmd_core * 5 + sin(t * 16 + cmd_core) * 3;
                var cmd_prev_x = cmd_cx + lengthdir_x(cmd_core_r, cmd_core_a);
                var cmd_prev_y = cmd_cy + lengthdir_y(cmd_core_r * 0.72, cmd_core_a);
                for (var cmd_k = 1; cmd_k <= 8; cmd_k++)
                {
                    var cmd_ka = cmd_core_a + cmd_k * 8;
                    var cmd_kx = cmd_cx + lengthdir_x(cmd_core_r, cmd_ka);
                    var cmd_ky = cmd_cy + lengthdir_y(cmd_core_r * 0.72, cmd_ka);
                    draw_set_alpha(alpha * (1 - cmd_fade) * 0.72);
                    draw_set_color(cmd_cols[cmd_core]);
                    draw_line_width(cmd_prev_x, cmd_prev_y, cmd_kx, cmd_ky, 3.2);
                    cmd_prev_x = cmd_kx; cmd_prev_y = cmd_ky;
                }
            }
            draw_set_alpha(alpha * (1 - cmd_fade) * 0.8);
            draw_set_color(make_color_rgb(255, 245, 220));
            draw_circle(cmd_cx, cmd_cy, 10 + sin(t * 22) * 4, false);
            draw_set_alpha(alpha * (1 - cmd_fade) * 0.9);
            draw_set_color(c_white);
            draw_circle(cmd_cx, cmd_cy, 3.5 + sin(t * 18) * 1.2, false);
        }
        break;

        case "element_affinity":
        {
            // 元素亲和：全屏级的元素觉醒。四种元素自屏幕边缘涌入，
            // 巨型环状灵域横跨战场，最终在角色周围交织成共鸣风暴。
            var aff_p = clamp(t, 0, 1);
            var aff_fade = clamp((aff_p - 0.82) / 0.18, 0, 1);
            var aff_cx = room_width * 0.5;
            var aff_cy = room_height * 0.48;
            var aff_w = room_width;
            var aff_h = room_height;
            var aff_cols = [make_color_rgb(255, 105, 48), make_color_rgb(65, 175, 245),
                make_color_rgb(145, 220, 125), make_color_rgb(178, 135, 245)];
            var aff_pale = [make_color_rgb(255, 220, 160), make_color_rgb(190, 240, 255),
                make_color_rgb(220, 255, 190), make_color_rgb(235, 205, 255)];
            var aff_bloom = sin(aff_p * pi);

            // 全屏薄雾染色，强度受控，保留战场与 UI 可读性。
            draw_set_alpha(alpha * (1 - aff_fade) * (0.035 + aff_bloom * 0.045));
            draw_set_color(make_color_rgb(105, 120, 185));
            draw_rectangle(0, 0, aff_w, aff_h, false);

            // 四方元素潮汐：从画面四边向中心弯折，宽细流交错而非单一射线。
            for (var aff_i = 0; aff_i < 4; aff_i++)
            {
                for (var aff_lane = 0; aff_lane < 5; aff_lane++)
                {
                    var aff_edge = aff_lane - 2;
                    var aff_start_x = aff_i == 0 ? -30 : (aff_i == 1 ? aff_w + 30 : aff_cx + aff_edge * 70);
                    var aff_start_y = aff_i == 2 ? -30 : (aff_i == 3 ? aff_h + 30 : aff_cy + aff_edge * 62);
                    if (aff_i < 2) aff_start_y = aff_cy + aff_edge * 78;
                    else aff_start_x = aff_cx + aff_edge * 90;
                    var aff_end_x = aff_cx + lengthdir_x(aff_lane * 17 + 20, aff_i * 90 + 25);
                    var aff_end_y = aff_cy + lengthdir_y(aff_lane * 13 + 16, aff_i * 90 + 25);
                    var aff_prev_x = lerp(aff_start_x, aff_end_x, clamp(aff_p * 1.35, 0, 1));
                    var aff_prev_y = lerp(aff_start_y, aff_end_y, clamp(aff_p * 1.35, 0, 1));
                    for (var aff_seg = 1; aff_seg <= 12; aff_seg++)
                    {
                        var aff_u = aff_seg / 12;
                        var aff_curve = sin(aff_u * pi) * (aff_i mod 2 == 0 ? 48 : -48);
                        var aff_x = lerp(aff_start_x, aff_end_x, aff_u) + aff_curve * (aff_i < 2 ? 0 : 1);
                        var aff_y = lerp(aff_start_y, aff_end_y, aff_u) + aff_curve * (aff_i < 2 ? 1 : 0);
                        draw_set_alpha(alpha * (1 - aff_fade) * (0.08 + 0.18 * sin(aff_u * pi)) * (0.5 + aff_bloom));
                        draw_set_color(aff_cols[aff_i]);
                        draw_line_width(aff_prev_x, aff_prev_y, aff_x, aff_y, (aff_lane mod 2 == 0 ? 10 : 4) * (1 - aff_u * 0.65));
                        aff_prev_x = aff_x; aff_prev_y = aff_y;
                    }
                }
            }

            // 巨型灵域：多个椭圆弧分层转动，横跨整个战场。
            for (var aff_ring = 0; aff_ring < 5; aff_ring++)
            {
                var aff_rx = (room_width * (0.23 + aff_ring * 0.095)) * clamp(aff_p * 2.8, 0, 1);
                var aff_ry = (room_height * (0.16 + aff_ring * 0.065)) * clamp(aff_p * 2.8, 0, 1);
                var aff_start = aff_ring * 29 + aff_p * (aff_ring mod 2 == 0 ? 92 : -76);
                var aff_prev_x = aff_cx + lengthdir_x(aff_rx, aff_start);
                var aff_prev_y = aff_cy + lengthdir_y(aff_ry, aff_start);
                for (var aff_seg = 1; aff_seg <= 42; aff_seg++)
                {
                    var aff_u = aff_seg / 42;
                    var aff_a = aff_start + aff_u * (232 + aff_ring * 17);
                    var aff_x = aff_cx + lengthdir_x(aff_rx, aff_a);
                    var aff_y = aff_cy + lengthdir_y(aff_ry, aff_a);
                    draw_set_alpha(alpha * (1 - aff_fade) * (0.12 + 0.08 * (aff_ring mod 3)));
                    draw_set_color(aff_cols[aff_ring mod 4]);
                    draw_line_width(aff_prev_x, aff_prev_y, aff_x, aff_y, aff_ring == 0 ? 3 : 1.4);
                    aff_prev_x = aff_x; aff_prev_y = aff_y;
                }
            }

            // 沿灵域分布的元素碎片与星点：四种形态、尺寸和运动节奏各不相同。
            for (var aff_bit = 0; aff_bit < 32; aff_bit++)
            {
                var aff_kind = aff_bit mod 4;
                var aff_a = aff_bit * 47 + aff_p * (aff_kind mod 2 == 0 ? 135 : -108);
                var aff_r = 75 + (aff_bit mod 8) * 39;
                var aff_x = aff_cx + lengthdir_x(aff_r * (room_width / 900), aff_a);
                var aff_y = aff_cy + lengthdir_y(aff_r * (room_height / 600), aff_a);
                draw_set_alpha(alpha * (1 - aff_fade) * (0.35 + 0.35 * sin(aff_p * 24 + aff_bit)));
                draw_set_color(aff_cols[aff_kind]);
                if (aff_kind == 0)
                {
                    draw_line_width(aff_x, aff_y + 7, aff_x + 3, aff_y - 8, 2.5);
                    draw_line_width(aff_x + 3, aff_y - 8, aff_x + 9, aff_y - 2, 1.2);
                }
                else if (aff_kind == 1)
                {
                    draw_circle(aff_x, aff_y, 3 + (aff_bit mod 3), true);
                    draw_line_width(aff_x - 7, aff_y + 3, aff_x + 6, aff_y - 4, 1);
                }
                else if (aff_kind == 2)
                {
                    draw_line_width(aff_x - 7, aff_y + 4, aff_x + 8, aff_y - 5, 2);
                    draw_line_width(aff_x - 1, aff_y + 1, aff_x + 2, aff_y - 9, 1);
                }
                else
                {
                    draw_circle(aff_x, aff_y, 4, true);
                    draw_line_width(aff_x - 5, aff_y, aff_x + 5, aff_y, 1.4);
                    draw_line_width(aff_x, aff_y - 5, aff_x, aff_y + 5, 1.4);
                }
                draw_set_alpha(alpha * (1 - aff_fade) * 0.55);
                draw_set_color(aff_pale[aff_kind]);
                draw_circle(aff_x, aff_y, 2.8, false);
            }

            // 最后在施法者位置点亮四象交汇，形成全屏灵域的中心。
            var aff_owner_x = fx.tx;
            var aff_owner_y = fx.ty - 22;
            draw_set_alpha(alpha * (1 - aff_fade) * 0.13);
            draw_set_color(make_color_rgb(225, 225, 255));
            draw_circle(aff_owner_x, aff_owner_y, 48 + aff_bloom * 78, false);
            for (var aff_spoke = 0; aff_spoke < 4; aff_spoke++)
            {
                var aff_sa = aff_spoke * 90 + aff_p * 160;
                draw_set_alpha(alpha * (1 - aff_fade) * 0.62);
                draw_set_color(aff_cols[aff_spoke]);
                draw_line_width(aff_owner_x + lengthdir_x(12, aff_sa),
                    aff_owner_y + lengthdir_y(12, aff_sa),
                    aff_owner_x + lengthdir_x(62 + aff_bloom * 34, aff_sa + 8),
                    aff_owner_y + lengthdir_y(38 + aff_bloom * 22, aff_sa + 8), 4);
            }
            draw_set_alpha(alpha * (1 - aff_fade) * 0.9);
            draw_set_color(c_white);
            draw_circle(aff_owner_x, aff_owner_y, 5 + aff_bloom * 5, false);
        }
        break;

        case "gourmet_pause":
        {
            // 品尝美食：以温热料理和层层香气表现“准备享用”，与元素发现的灵光完全区分。
            var gourmet_p = clamp(t, 0, 1);
            var gourmet_fade = clamp((gourmet_p - 0.78) / 0.22, 0, 1);
            var gourmet_bob = sin(gourmet_p * 18) * 3;
            var gourmet_x = fx.tx;
            var gourmet_y = fx.ty - 24 + gourmet_bob;
            var gourmet_a = alpha * (1 - gourmet_fade);

            // 盘沿：双层椭圆与局部釉面高光。
            draw_set_alpha(gourmet_a * 0.62);
            draw_set_color(make_color_rgb(218, 194, 157));
            draw_ellipse(gourmet_x - 39, gourmet_y + 17, gourmet_x + 39, gourmet_y + 34, true);
            draw_set_alpha(gourmet_a * 0.9);
            draw_set_color(make_color_rgb(246, 232, 205));
            draw_ellipse(gourmet_x - 35, gourmet_y + 15, gourmet_x + 35, gourmet_y + 29, false);
            draw_set_alpha(gourmet_a * 0.48);
            draw_set_color(make_color_rgb(173, 139, 102));
            _draw_vfx_ellipse_arc(gourmet_x, gourmet_y + 23, 29, 6, 190, 350, 1.5);

            // 料理本身有琥珀色主层、浅金中心和青绿、朱红配料。
            draw_set_alpha(gourmet_a * 0.82);
            draw_set_color(make_color_rgb(218, 145, 70));
            draw_ellipse(gourmet_x - 24, gourmet_y + 5, gourmet_x + 24, gourmet_y + 23, true);
            draw_set_alpha(gourmet_a * 0.86);
            draw_set_color(make_color_rgb(245, 196, 111));
            draw_ellipse(gourmet_x - 15, gourmet_y + 7, gourmet_x + 12, gourmet_y + 19, true);
            for (var gourmet_g = 0; gourmet_g < 5; gourmet_g++)
            {
                var gourmet_ga = 205 + gourmet_g * 37 + sin(gourmet_p * 13 + gourmet_g) * 9;
                var gourmet_gx = gourmet_x + lengthdir_x(17 + (gourmet_g mod 3) * 4, gourmet_ga);
                var gourmet_gy = gourmet_y + 13 + lengthdir_y(6, gourmet_ga);
                draw_set_alpha(gourmet_a * 0.82);
                draw_set_color((gourmet_g mod 2 == 0) ? make_color_rgb(123, 174, 112) : make_color_rgb(213, 103, 78));
                draw_ellipse(gourmet_gx - 3, gourmet_gy - 1, gourmet_gx + 3, gourmet_gy + 2, true);
            }

            // 三缕不同节奏的蒸汽：乳白、淡金、浅青，逐渐上升散开。
            for (var gourmet_s = 0; gourmet_s < 3; gourmet_s++)
            {
                var gourmet_sx = gourmet_x + (gourmet_s - 1) * 13;
                var gourmet_phase = gourmet_p * (210 + gourmet_s * 24) + gourmet_s * 73;
                var gourmet_prev_x = gourmet_sx;
                var gourmet_prev_y = gourmet_y + 5;
                for (var gourmet_seg = 1; gourmet_seg <= 7; gourmet_seg++)
                {
                    var gourmet_u = gourmet_seg / 7;
                    var gourmet_nx = gourmet_sx + sin(gourmet_phase + gourmet_u * 190) * (4 + gourmet_u * 8);
                    var gourmet_ny = gourmet_y - 4 - gourmet_u * (31 + gourmet_s * 4);
                    draw_set_alpha(gourmet_a * (0.72 - gourmet_u * 0.42));
                    draw_set_color((gourmet_s == 0) ? make_color_rgb(255, 242, 216)
                        : ((gourmet_s == 1) ? make_color_rgb(242, 194, 126) : make_color_rgb(190, 222, 205)));
                    draw_line_width(gourmet_prev_x, gourmet_prev_y, gourmet_nx, gourmet_ny, 3.2 - gourmet_u * 1.7);
                    gourmet_prev_x = gourmet_nx;
                    gourmet_prev_y = gourmet_ny;
                }
            }

            // 香料碎屑和细小暖光采用不对称分布。
            for (var gourmet_k = 0; gourmet_k < 9; gourmet_k++)
            {
                var gourmet_ka = gourmet_k * 41 + 17;
                var gourmet_kr = 28 + (gourmet_k mod 4) * 9;
                var gourmet_kx = gourmet_x + lengthdir_x(gourmet_kr, gourmet_ka + gourmet_p * 34);
                var gourmet_ky = gourmet_y - 5 + lengthdir_y(gourmet_kr * 0.62, gourmet_ka);
                draw_set_alpha(gourmet_a * (0.38 + 0.28 * sin(gourmet_p * 22 + gourmet_k)));
                draw_set_color((gourmet_k mod 3 == 0) ? make_color_rgb(255, 224, 153)
                    : ((gourmet_k mod 3 == 1) ? make_color_rgb(192, 211, 164) : make_color_rgb(239, 174, 130)));
                draw_line_width(gourmet_kx - 2, gourmet_ky + 2, gourmet_kx + 2, gourmet_ky - 2, 1.5);
            }
        }
        break;

        case "starter_discover":
        {
            // 初始牌发现：四枚不同结构的元素徽记在角色周围展开，
            // 不是四个小光点；每枚徽记都有独立轮廓、材质线和内部刻纹。
            var discover_p = clamp(t, 0, 1);
            var discover_open = clamp(discover_p / 0.38, 0, 1);
            var discover_fade = clamp((discover_p - 0.78) / 0.22, 0, 1);
            var discover_live = 1 - discover_fade;
            var discover_cols = [make_color_rgb(255, 142, 74), make_color_rgb(105, 205, 245),
                make_color_rgb(155, 225, 177), make_color_rgb(196, 166, 239)];
            var discover_lights = [make_color_rgb(255, 224, 166), make_color_rgb(220, 249, 255),
                make_color_rgb(225, 255, 225), make_color_rgb(240, 226, 255)];
            var discover_cx = fx.tx;
            var discover_cy = fx.ty - 34;
            var discover_angles = [-145, -35, 55, 145];

            // 四枚徽记从角色身侧向外展开，位置覆盖肩部、身体两侧与脚边。
            for (var discover_i = 0; discover_i < 4; discover_i++)
            {
                var discover_a = discover_angles[discover_i] + sin(discover_p * 9 + discover_i) * 4;
                var discover_r = lerp(24, 104, discover_open * discover_open * (3 - 2 * discover_open));
                var discover_x = discover_cx + lengthdir_x(discover_r, discover_a);
                var discover_y = discover_cy + lengthdir_y(discover_r * 0.68, discover_a);
                var discover_rot = discover_p * (discover_i mod 2 == 0 ? 38 : -32) + discover_i * 17;
                var discover_col = discover_cols[discover_i];
                var discover_light = discover_lights[discover_i];

                // 每枚徽记外侧保留不闭合的双层轮廓，像独立的元素印章。
                draw_set_alpha(alpha * discover_live * 0.42);
                draw_set_color(discover_col);
                draw_circle(discover_x, discover_y, 28 * discover_open + 8, false);
                draw_set_alpha(alpha * discover_live * 0.72);
                draw_set_color(discover_light);
                draw_circle(discover_x, discover_y, 21 * discover_open + 6, false);

                // 火：三段向上回卷的焰舌，中心有细长焰芯。
                if (discover_i == 0)
                {
                    draw_set_alpha(alpha * discover_live * 0.9);
                    draw_set_color(discover_col);
                    draw_line_width(discover_x - 13, discover_y + 13, discover_x - 17, discover_y - 2, 7);
                    draw_line_width(discover_x - 17, discover_y - 2, discover_x - 3, discover_y - 17, 6);
                    draw_line_width(discover_x - 3, discover_y - 17, discover_x + 13, discover_y - 25, 2.5);
                    draw_line_width(discover_x + 13, discover_y - 25, discover_x + 8, discover_y - 8, 4);
                    draw_set_color(discover_light);
                    draw_line_width(discover_x - 7, discover_y + 8, discover_x - 4, discover_y - 8, 2);
                    draw_line_width(discover_x - 4, discover_y - 8, discover_x + 8, discover_y - 20, 1.4);
                    draw_line_width(discover_x - 22, discover_y + 18, discover_x - 12, discover_y + 21, 1.2);
                }
                // 水：厚薄不同的弯月水滴，内侧有折射面和横向水纹。
                else if (discover_i == 1)
                {
                    draw_set_alpha(alpha * discover_live * 0.88);
                    draw_set_color(discover_col);
                    draw_triangle(discover_x, discover_y - 25, discover_x - 18, discover_y + 7,
                        discover_x - 2, discover_y + 19, false);
                    draw_triangle(discover_x, discover_y - 25, discover_x - 2, discover_y + 19,
                        discover_x + 17, discover_y + 5, false);
                    draw_set_color(discover_light);
                    draw_line_width(discover_x - 7, discover_y + 8, discover_x - 1, discover_y - 13, 2.1);
                    draw_line_width(discover_x - 1, discover_y - 13, discover_x + 7, discover_y - 20, 1.2);
                    draw_line_width(discover_x - 11, discover_y + 2, discover_x + 7, discover_y + 2, 1.1);
                    draw_line_width(discover_x - 7, discover_y + 9, discover_x + 5, discover_y + 12, 1);
                }
                // 风：一片完整羽形徽记，主羽轴与不等长羽枝明确可辨。
                else if (discover_i == 2)
                {
                    draw_set_alpha(alpha * discover_live * 0.88);
                    draw_set_color(discover_col);
                    draw_line_width(discover_x - 23, discover_y + 13, discover_x + 21, discover_y - 16, 5.5);
                    for (var discover_b = 0; discover_b < 5; discover_b++)
                    {
                        var discover_u = discover_b / 4;
                        var discover_bx = lerp(discover_x - 15, discover_x + 14, discover_u);
                        var discover_by = lerp(discover_y + 8, discover_y - 12, discover_u);
                        var discover_side = (discover_b mod 2 == 0) ? -1 : 1;
                        draw_line_width(discover_bx, discover_by,
                            discover_bx + discover_side * (10 + discover_u * 5),
                            discover_by - 8 - (1 - discover_u) * 5, 2.1);
                    }
                    draw_set_color(discover_light);
                    draw_line_width(discover_x - 18, discover_y + 10, discover_x + 17, discover_y - 13, 1.3);
                    draw_line_width(discover_x + 16, discover_y - 13, discover_x + 25, discover_y - 23, 1.4);
                }
                // 土：立体切面晶体，中央晶脊和两侧不同明暗面表现厚度。
                else
                {
                    draw_set_alpha(alpha * discover_live * 0.9);
                    draw_set_color(discover_col);
                    draw_triangle(discover_x, discover_y - 25, discover_x - 17, discover_y + 8,
                        discover_x - 2, discover_y + 19, false);
                    draw_set_color(make_color_rgb(139, 112, 184));
                    draw_triangle(discover_x, discover_y - 25, discover_x - 2, discover_y + 19,
                        discover_x + 18, discover_y + 7, false);
                    draw_set_color(discover_light);
                    draw_line_width(discover_x, discover_y - 20, discover_x - 8, discover_y + 5, 2);
                    draw_line_width(discover_x + 2, discover_y - 12, discover_x + 11, discover_y + 5, 1.2);
                    draw_line_width(discover_x - 8, discover_y + 5, discover_x - 2, discover_y + 15, 1);
                }

                // 每枚徽记外围有两段错位短弧和三道刻度，强调其正在被辨认。
                for (var discover_arc = 0; discover_arc < 2; discover_arc++)
                {
                    var discover_start = discover_rot + discover_arc * 180 + 18;
                    var discover_prev_x = discover_x + lengthdir_x(34, discover_start);
                    var discover_prev_y = discover_y + lengthdir_y(23, discover_start);
                    for (var discover_seg = 1; discover_seg <= 7; discover_seg++)
                    {
                        var discover_u = discover_seg / 7;
                        var discover_ang = discover_start + discover_u * 76;
                        var discover_nx = discover_x + lengthdir_x(34, discover_ang);
                        var discover_ny = discover_y + lengthdir_y(23, discover_ang);
                        draw_set_alpha(alpha * discover_live * 0.48);
                        draw_set_color(discover_col);
                        draw_line_width(discover_prev_x, discover_prev_y, discover_nx, discover_ny, 1.5);
                        discover_prev_x = discover_nx;
                        discover_prev_y = discover_ny;
                    }
                }
                for (var discover_tick = 0; discover_tick < 3; discover_tick++)
                {
                    var discover_ta = discover_rot + 115 + discover_tick * 65;
                    var discover_ix = discover_x + lengthdir_x(30, discover_ta);
                    var discover_iy = discover_y + lengthdir_y(20, discover_ta);
                    draw_set_alpha(alpha * discover_live * 0.72);
                    draw_set_color(discover_light);
                    draw_line_width(discover_ix, discover_iy,
                        discover_ix + lengthdir_x(6, discover_ta), discover_iy + lengthdir_y(4, discover_ta), 1.4);
                }
            }

            // 角色周围展开四条不同长度的识别刻线，不把主体压成一圈普通光环。
            for (var discover_spoke = 0; discover_spoke < 4; discover_spoke++)
            {
                var discover_sa = discover_spoke * 90 + 45 + discover_p * 16;
                var discover_inner = 42 + discover_open * 12;
                var discover_outer = 78 + discover_open * 42;
                var discover_sx = discover_cx + lengthdir_x(discover_inner, discover_sa);
                var discover_sy = discover_cy + lengthdir_y(discover_inner * 0.62, discover_sa);
                var discover_ex = discover_cx + lengthdir_x(discover_outer, discover_sa + 5);
                var discover_ey = discover_cy + lengthdir_y(discover_outer * 0.62, discover_sa + 5);
                draw_set_alpha(alpha * discover_live * 0.3);
                draw_set_color(discover_cols[discover_spoke]);
                draw_line_width(discover_sx, discover_sy, discover_ex, discover_ey, 2.1);
                draw_set_alpha(alpha * discover_live * 0.72);
                draw_set_color(discover_lights[discover_spoke]);
                draw_circle(discover_ex, discover_ey, 2.2, false);
            }

            // 四象中心只留下细小的交汇刻痕，视觉重点仍在四枚元素徽记。
            draw_set_alpha(alpha * discover_live * 0.36);
            draw_set_color(make_color_rgb(205, 220, 245));
            draw_circle(discover_cx, discover_cy, 34 + discover_open * 9, false);
            draw_set_alpha(alpha * discover_live * 0.86);
            draw_set_color(c_white);
            draw_circle(discover_cx, discover_cy, 3.2, false);
        }
        break;

        case "element_gather":
        {
            // 召集元素：以有前后层次、投影和侧面的立体元素实体呈现。
            // 四种元素从角色周围不同深度进入，不画成贴在画布上的细线图案。
            var eg_p = clamp(t, 0, 1);
            var eg_fade = clamp((eg_p - 0.88) / 0.12, 0, 1);
            var eg_live = 1 - eg_fade;
            var eg_cx = fx.tx;
            var eg_cy = fx.ty - 72;
            var eg_gather = eg_p * eg_p * (3 - 2 * eg_p);
            var eg_depth = 0.78 + 0.22 * sin(eg_p * pi);

            // 角色脚边投影：元素实体有明确的落点和离地高度。
            var eg_shadow_alpha = alpha * eg_live * 0.24;
            draw_set_alpha(eg_shadow_alpha);
            draw_set_color(make_color_rgb(30, 34, 48));
            draw_ellipse(eg_cx - 95, fx.ty + 40, eg_cx + 95, fx.ty + 64, false);

            // 火：不是一条折线，而是一枚向上卷曲的立体火焰。
            var eg_fx = lerp(eg_cx - 122, eg_cx - 30, eg_gather);
            var eg_fy = lerp(eg_cy - 62, eg_cy - 16, eg_gather) + sin(eg_p * 7) * 4;
            var eg_fw = 25 * eg_depth;
            var eg_fh = 54 * eg_depth;
            draw_set_alpha(alpha * eg_live * 0.22);
            draw_set_color(make_color_rgb(255, 105, 38));
            draw_ellipse(eg_fx - 25, eg_fy + 30, eg_fx + 25, eg_fy + 39, false);
            // 外焰轮廓与背面暗层。
            draw_set_alpha(alpha * eg_live * 0.92);
            draw_set_color(make_color_rgb(184, 48, 25));
            draw_triangle(eg_fx - eg_fw, eg_fy + eg_fh * 0.55,
                eg_fx - eg_fw * 0.62, eg_fy - eg_fh * 0.12,
                eg_fx + eg_fw * 0.18, eg_fy - eg_fh, false);
            draw_triangle(eg_fx - eg_fw * 0.62, eg_fy - eg_fh * 0.12,
                eg_fx + eg_fw * 0.18, eg_fy - eg_fh,
                eg_fx + eg_fw, eg_fy + eg_fh * 0.5, false);
            // 正面主焰面与侧向厚度。
            draw_set_color(make_color_rgb(255, 112, 39));
            draw_triangle(eg_fx - eg_fw * 0.62, eg_fy + eg_fh * 0.45,
                eg_fx - eg_fw * 0.24, eg_fy - eg_fh * 0.18,
                eg_fx + eg_fw * 0.1, eg_fy - eg_fh * 0.72, false);
            draw_set_color(make_color_rgb(255, 177, 69));
            draw_triangle(eg_fx - eg_fw * 0.24, eg_fy - eg_fh * 0.18,
                eg_fx + eg_fw * 0.1, eg_fy - eg_fh * 0.72,
                eg_fx + eg_fw * 0.62, eg_fy + eg_fh * 0.42, false);
            draw_set_color(make_color_rgb(255, 226, 151));
            draw_triangle(eg_fx - 3, eg_fy + eg_fh * 0.25,
                eg_fx + 1, eg_fy - eg_fh * 0.48,
                eg_fx + 9, eg_fy + eg_fh * 0.2, false);
            // 火焰内部的弯曲焰脉，强调卷曲而非平面描边。
            draw_set_color(make_color_rgb(255, 244, 199));
            draw_line_width(eg_fx - 7, eg_fy + 25, eg_fx - 1, eg_fy + 4, 2.2);
            draw_line_width(eg_fx - 1, eg_fy + 4, eg_fx + 8, eg_fy - 24, 1.4);

            // 水：厚实的悬浮水滴，背面暗蓝、正面透明亮面，带有椭圆折射高光。
            var eg_wx = lerp(eg_cx + 120, eg_cx + 30, eg_gather);
            var eg_wy = lerp(eg_cy - 42, eg_cy - 5, eg_gather) + cos(eg_p * 6) * 3;
            var eg_wr = 25 * eg_depth;
            draw_set_alpha(alpha * eg_live * 0.22);
            draw_set_color(make_color_rgb(30, 54, 83));
            draw_ellipse(eg_wx - 28, eg_wy + 34, eg_wx + 28, eg_wy + 43, false);
            draw_set_alpha(alpha * eg_live * 0.95);
            draw_set_color(make_color_rgb(30, 105, 170));
            draw_triangle(eg_wx, eg_wy - 48 * eg_depth, eg_wx - eg_wr, eg_wy + 12,
                eg_wx + 2, eg_wy + 30, false);
            draw_set_color(make_color_rgb(66, 177, 225));
            draw_triangle(eg_wx, eg_wy - 48 * eg_depth, eg_wx + 2, eg_wy + 30,
                eg_wx + eg_wr, eg_wy + 10, false);
            draw_set_color(make_color_rgb(146, 224, 249));
            draw_triangle(eg_wx, eg_wy - 48 * eg_depth, eg_wx - eg_wr * 0.18, eg_wy + 9,
                eg_wx + eg_wr * 0.52, eg_wy + 4, false);
            draw_set_alpha(alpha * eg_live * 0.72);
            draw_set_color(make_color_rgb(226, 250, 255));
            draw_ellipse(eg_wx - 12, eg_wy - 15, eg_wx - 3, eg_wy + 8, false);
            draw_line_width(eg_wx + 9, eg_wy - 2, eg_wx + 17, eg_wy + 12, 1.6);
            draw_line_width(eg_wx - 4, eg_wy + 20, eg_wx + 10, eg_wy + 24, 1.2);

            // 风：改为有体积的三维旋流，不再画羽毛形状或一根主轴。
            // 三道不同高度的椭圆风带形成前后穿插，宽面与窄边交替呈现厚度。
            var eg_vx = lerp(eg_cx + 8, eg_cx, eg_gather);
            var eg_vy = lerp(eg_cy - 148, eg_cy - 26, eg_gather) + sin(eg_p * 8) * 4;
            var eg_vrot = eg_p * 150;
            for (var eg_vr = 0; eg_vr < 3; eg_vr++)
            {
                var eg_vry = eg_vy + (eg_vr - 1) * 13;
                var eg_vrx = 37 + eg_vr * 7;
                var eg_vrh = 10 + eg_vr * 2;
                var eg_va = eg_vrot + eg_vr * 58;
                // 远侧暗面。
                draw_set_alpha(alpha * eg_live * 0.42);
                draw_set_color(make_color_rgb(48, 119, 126));
                draw_ellipse(eg_vx - eg_vrx, eg_vry - eg_vrh,
                    eg_vx + eg_vrx, eg_vry + eg_vrh, false);
                // 中间的宽风带以断开的亮面表现扭转，而非完整平面圆环。
                draw_set_alpha(alpha * eg_live * 0.88);
                draw_set_color(make_color_rgb(115, 220, 201));
                for (var eg_vs = 0; eg_vs < 2; eg_vs++)
                {
                    var eg_vstart = eg_va + eg_vs * 180 + 28;
                    var eg_vend = eg_vstart + 112;
                    var eg_vpx = eg_vx + lengthdir_x(eg_vrx, eg_vstart);
                    var eg_vpy = eg_vry + lengthdir_y(eg_vrh, eg_vstart);
                    var eg_vqx = eg_vx + lengthdir_x(eg_vrx, eg_vend);
                    var eg_vqy = eg_vry + lengthdir_y(eg_vrh, eg_vend);
                    draw_line_width(eg_vpx, eg_vpy, eg_vqx, eg_vqy, 5.5 - eg_vr * 0.7);
                    draw_set_color(make_color_rgb(215, 255, 245));
                    draw_line_width(eg_vpx, eg_vpy - 2, eg_vqx, eg_vqy - 2, 1.2);
                    draw_set_color(make_color_rgb(115, 220, 201));
                }
                // 旋流前后交错的短切面，制造明显的空间厚度。
                var eg_vfront = eg_va + 92;
                var eg_vback = eg_va + 258;
                draw_set_color(make_color_rgb(39, 100, 116));
                draw_triangle(eg_vx + lengthdir_x(eg_vrx, eg_vfront),
                    eg_vry + lengthdir_y(eg_vrh, eg_vfront),
                    eg_vx + lengthdir_x(eg_vrx * 0.72, eg_vfront + 22),
                    eg_vry - 9,
                    eg_vx + lengthdir_x(eg_vrx, eg_vback),
                    eg_vry + lengthdir_y(eg_vrh, eg_vback), false);
            }
            // 风旋流的中心空腔保留暗部，避免看成一块平涂色斑。
            draw_set_alpha(alpha * eg_live * 0.55);
            draw_set_color(make_color_rgb(33, 73, 83));
            draw_ellipse(eg_vx - 13, eg_vy - 7, eg_vx + 13, eg_vy + 7, false);
            draw_set_alpha(alpha * eg_live * 0.9);
            draw_set_color(make_color_rgb(224, 255, 247));
            draw_ellipse(eg_vx - 5, eg_vy - 2, eg_vx + 5, eg_vy + 2, false);

            // 土：立体晶簇由主晶面、侧面和背部暗面构成，底部有接触投影。
            var eg_gx = lerp(eg_cx - 42, eg_cx - 4, eg_gather);
            var eg_gy = lerp(eg_cy + 126, eg_cy + 17, eg_gather);
            var eg_gw = 21 * eg_depth;
            var eg_gh = 58 * eg_depth;
            draw_set_alpha(alpha * eg_live * 0.22);
            draw_set_color(make_color_rgb(49, 39, 70));
            draw_ellipse(eg_gx - 25, eg_gy + 17, eg_gx + 25, eg_gy + 25, false);
            // 后侧暗面。
            draw_set_alpha(alpha * eg_live * 0.92);
            draw_set_color(make_color_rgb(91, 71, 130));
            draw_triangle(eg_gx, eg_gy - eg_gh, eg_gx - eg_gw, eg_gy + 9,
                eg_gx + 4, eg_gy + 20, false);
            draw_triangle(eg_gx, eg_gy - eg_gh, eg_gx + 4, eg_gy + 20,
                eg_gx + eg_gw, eg_gy + 8, false);
            // 正面左亮面与右侧厚面。
            draw_set_color(make_color_rgb(190, 165, 229));
            draw_triangle(eg_gx, eg_gy - eg_gh, eg_gx - eg_gw, eg_gy + 9,
                eg_gx - 3, eg_gy + 13, false);
            draw_set_color(make_color_rgb(126, 99, 176));
            draw_triangle(eg_gx, eg_gy - eg_gh, eg_gx - 3, eg_gy + 13,
                eg_gx + eg_gw, eg_gy + 8, false);
            draw_set_color(make_color_rgb(235, 221, 251));
            draw_line_width(eg_gx, eg_gy - eg_gh + 7, eg_gx - 10, eg_gy + 3, 1.8);
            draw_line_width(eg_gx + 2, eg_gy - eg_gh + 17, eg_gx + 12, eg_gy + 2, 1.1);
            draw_line_width(eg_gx - 8, eg_gy + 4, eg_gx - 2, eg_gy + 12, 1.0);

            // 元素各自留下不同材质的短尾迹，强调实体在空间中移动。
            draw_set_alpha(alpha * eg_live * 0.36);
            draw_set_color(make_color_rgb(255, 181, 91));
            draw_line_width(eg_fx - 22, eg_fy + 29, eg_fx - 40, eg_fy + 43, 1.8);
            draw_set_color(make_color_rgb(130, 218, 248));
            draw_line_width(eg_wx + 20, eg_wy + 22, eg_wx + 38, eg_wy + 32, 1.8);
            draw_set_color(make_color_rgb(160, 238, 222));
            draw_line_width(eg_vx - 42, eg_vy + 18, eg_vx - 58, eg_vy + 27, 2.0);
            draw_set_color(make_color_rgb(203, 183, 236));
            draw_line_width(eg_gx + 18, eg_gy + 17, eg_gx + 31, eg_gy + 25, 1.8);

            // 四股元素最终在胸前形成空间交汇：前后错开的晶片，不是二维圆形图标。
            var eg_burst = 1 + sin(eg_p * pi) * 0.16;
            for (var eg_q = 0; eg_q < 4; eg_q++)
            {
                var eg_qa = eg_q * 90 + 45;
                var eg_qx = eg_cx + lengthdir_x(24 * eg_burst, eg_qa);
                var eg_qy = eg_cy + lengthdir_y(16 * eg_burst, eg_qa);
                draw_set_alpha(alpha * eg_live * 0.72);
                draw_set_color([make_color_rgb(255, 150, 78), make_color_rgb(113, 207, 244),
                    make_color_rgb(140, 224, 194), make_color_rgb(196, 174, 235)][eg_q]);
                draw_line_width(eg_cx, eg_cy, eg_qx, eg_qy, 2.0);
                draw_circle(eg_qx, eg_qy, 2.2, false);
            }
            draw_set_alpha(alpha * eg_live * 0.9);
            draw_set_color(c_white);
            draw_ellipse(eg_cx - 4, eg_cy - 2, eg_cx + 4, eg_cy + 2, false);
        }
        break;
        case "energy_pulse":
        {
            // 临时魔力：从脚下贯穿头顶的三层能量潮，宽幅波纹与金色脉络包裹全身。
            var ep_p=clamp(t,0,1), ep_fade=clamp((ep_p-0.82)/0.18,0,1);
            for(var ep_layer=0;ep_layer<4;ep_layer++)
            {
                var ep_phase=(ep_p*1.35+ep_layer*0.24) mod 1;
                var ep_y=fx.ty+72-ep_phase*250;
                var ep_w=52+sin(ep_phase*pi)*42;
                draw_set_alpha(alpha*(1-ep_fade)*0.14);
                draw_set_color(make_color_rgb(65,135,225));
                draw_ellipse(fx.tx-ep_w,ep_y-18,fx.tx+ep_w,ep_y+18,false);
                draw_set_alpha(alpha*(1-ep_fade)*0.68);
                draw_set_color(make_color_rgb(255,190,90));
                for(var ep_strand=0;ep_strand<3;ep_strand++)
                {
                    var ep_off=(ep_strand-1)*ep_w*0.48;
                    draw_line_width(fx.tx-ep_w*0.62+ep_off,ep_y+10,
                        fx.tx+ep_off*0.35,ep_y-11,3.2-ep_strand*0.45);
                    draw_line_width(fx.tx+ep_off*0.35,ep_y-11,
                        fx.tx+ep_w*0.62+ep_off,ep_y+8,2.2);
                }
                for(var ep_spark=0;ep_spark<7;ep_spark++)
                {
                    var ep_x=fx.tx+sin(ep_p*19+ep_layer*2+ep_spark*1.7)*ep_w*0.82;
                    var ep_sy=ep_y+cos(ep_p*15+ep_spark*2)*15;
                    draw_set_alpha(alpha*(1-ep_fade)*0.85);
                    draw_set_color(ep_spark mod 2==0?c_white:make_color_rgb(255,215,135));
                    draw_circle(ep_x,ep_sy,1.5+(ep_spark mod 3),false);
                }
            }
            // 头顶与脚边分别出现扩张波环，明确表现能量贯穿身体。
            for(var ep_end=0;ep_end<2;ep_end++)
            {
                var ep_cy=fx.ty+(ep_end==0?-158:58);
                var ep_r=22+frac(ep_p*2.2+ep_end*0.5)*48;
                draw_set_alpha(alpha*(1-ep_fade)*0.55);
                draw_set_color(make_color_rgb(100,175,245));
                draw_ellipse(fx.tx-ep_r,ep_cy-ep_r*0.28,fx.tx+ep_r,ep_cy+ep_r*0.28,false);
                draw_set_alpha(alpha*(1-ep_fade)*0.75);
                draw_set_color(make_color_rgb(255,220,150));
                draw_line_width(fx.tx-ep_r*0.7,ep_cy,fx.tx+ep_r*0.7,ep_cy,2);
            }
            draw_set_alpha(alpha*(1-ep_fade)*0.95);
            draw_set_color(make_color_rgb(255,225,155));
            draw_circle(fx.tx,fx.ty-74,10+sin(ep_p*20)*3,false);
            draw_set_color(c_white); draw_circle(fx.tx-2,fx.ty-77,3.5,false);
        }
        break;
        case "mana_channel":
        {
            // 凝聚魔力：立体倾斜轨道。旋转方向不变，但轨道具有明显的前后深度、
            // 高低起伏与遮挡关系，避免变成贴在画面上的扁平椭圆。
            var mc_p=clamp(t,0,1);
            var mc_fade=clamp((mc_p-0.88)/0.12,0,1);
            var mc_live=1-mc_fade;
            var mc_cx=fx.tx;
            var mc_cy=fx.ty-66;
            var mc_turn=mc_p*360;
            var mc_tilt=24+sin(mc_p*180)*5;

            // 两条倾斜角度不同的魔力轨道，分别形成远侧、近侧的空间层次。
            for(var mc_orbit=0;mc_orbit<2;mc_orbit++)
            {
                var mc_phase=mc_turn+(mc_orbit*172);
                var mc_rx=(mc_orbit==0)?94:76;
                var mc_rz=(mc_orbit==0)?52:43;
                var mc_tilt2=(mc_orbit==0)?mc_tilt:-31;
                var mc_prev_x=mc_cx+cos(mc_phase)*mc_rx;
                var mc_prev_y=mc_cy+sin(mc_phase)*mc_rz;
                for(var mc_seg=1;mc_seg<=72;mc_seg++)
                {
                    var mc_u=mc_seg/72;
                    var mc_a=mc_phase+mc_u*300;
                    var mc_depth=sin(mc_a);
                    var mc_x=mc_cx+cos(mc_a)*mc_rx;
                    var mc_y=mc_cy+sin(mc_a)*mc_rz
                        +cos(mc_a)*sin(mc_tilt2)*23;
                    var mc_front=clamp((mc_depth+0.15)*1.15,0,1);
                    var mc_width=(mc_orbit==0?7.5:5.2)*(0.72+mc_front*0.5);
                    var mc_back_alpha=0.22+mc_front*0.72;

                    // 远侧轨道偏暗偏细，近侧则更亮、更厚，形成绕过身体的遮挡感。
                    draw_set_alpha(alpha*mc_live*mc_back_alpha*0.22);
                    draw_set_color(mc_orbit==0?make_color_rgb(115,91,165):make_color_rgb(125,145,205));
                    draw_line_width(mc_prev_x,mc_prev_y,mc_x,mc_y,mc_width*2.3);
                    draw_set_alpha(alpha*mc_live*mc_back_alpha);
                    draw_set_color(mc_orbit==0?make_color_rgb(204,184,239):make_color_rgb(170,211,245));
                    draw_line_width(mc_prev_x,mc_prev_y,mc_x,mc_y,mc_width*0.42);
                    if(mc_seg mod 12==0)
                    {
                        draw_set_alpha(alpha*mc_live*mc_back_alpha*0.85);
                        draw_set_color(c_white);
                        draw_circle(mc_x,mc_y,1.6+mc_front*1.2,false);
                    }
                    mc_prev_x=mc_x;
                    mc_prev_y=mc_y;
                }
            }

            // 沿轨道运行的三枚立体魔力晶体：近处更大更亮，远处更小更暗。
            for(var mc_shard=0;mc_shard<3;mc_shard++)
            {
                var mc_a=mc_turn+mc_shard*120+38;
                var mc_front=clamp((sin(mc_a)+0.15)*1.15,0,1);
                var mc_x=mc_cx+cos(mc_a)*(88-mc_shard*5);
                var mc_y=mc_cy+sin(mc_a)*(48-mc_shard*3)
                    +cos(mc_a)*sin(mc_tilt)*23;
                var mc_size=3.5+mc_front*3.2;
                draw_set_alpha(alpha*mc_live*(0.38+mc_front*0.55));
                draw_set_color(make_color_rgb(174,151,220));
                draw_triangle(mc_x,mc_y-mc_size*1.8,mc_x+mc_size,mc_y,
                    mc_x,mc_y+mc_size*1.8,false);
                draw_triangle(mc_x,mc_y-mc_size*1.8,mc_x-mc_size,mc_y,
                    mc_x,mc_y+mc_size*1.8,false);
                draw_set_alpha(alpha*mc_live*(0.5+mc_front*0.45));
                draw_set_color(c_white);
                draw_line_width(mc_x,mc_y-mc_size*1.3,mc_x,mc_y+mc_size*1.2,1.3);
            }

            // 胸前凝聚核采用上下错层的椭球与高光，不是单独的平面圆点。
            var mc_pulse=1+sin(mc_p*pi*2)*0.1;
            draw_set_alpha(alpha*mc_live*0.13);
            draw_set_color(make_color_rgb(125,104,178));
            draw_ellipse(mc_cx-19*mc_pulse,mc_cy-9*mc_pulse+8,
                mc_cx+19*mc_pulse,mc_cy+9*mc_pulse+8,false);
            draw_set_alpha(alpha*mc_live*0.55);
            draw_set_color(make_color_rgb(174,151,220));
            draw_ellipse(mc_cx-13*mc_pulse,mc_cy-19*mc_pulse,
                mc_cx+13*mc_pulse,mc_cy+19*mc_pulse,false);
            draw_set_alpha(alpha*mc_live*0.88);
            draw_set_color(make_color_rgb(225,215,248));
            draw_ellipse(mc_cx-6*mc_pulse,mc_cy-11*mc_pulse,
                mc_cx+6*mc_pulse,mc_cy+11*mc_pulse,false);
            draw_set_alpha(alpha*mc_live*0.95);
            draw_set_color(c_white);
            draw_circle(mc_cx-2,mc_cy-5,2.8,false);
        }
        break;
        case "palm_sun":
        {
            // 掌中微日：三枚微日悬在胸前，使用明确的前后景深，而不是贴在裙摆附近。
            var ps_p = clamp(t, 0, 1);
            var ps_fade = clamp((ps_p - 0.82) / 0.18, 0, 1);
            var ps_live = 1 - ps_fade;

            // 先画远侧两枚，再画中央近侧微日，形成遮挡关系。
            for (var ps_order = 0; ps_order < 3; ps_order++)
            {
                var ps_i = (ps_order == 0) ? 0 : ((ps_order == 1) ? 2 : 1);
                var ps_scale = (ps_i == 1) ? 1.22 : ((ps_i == 0) ? 0.70 : 0.84);
                var ps_x = fx.tx + (ps_i - 1) * 48 * ((ps_i == 1) ? 1 : 1.12);
                var ps_y = fx.ty - ((ps_i == 1) ? 112 : 126) + sin(ps_p * 5 + ps_i * 1.9) * 3;
                var ps_r = (18 + sin(ps_p * 11 + ps_i) * 1.1) * ps_scale;
                var ps_flat = 0.72;

                // 远近投影：近侧球体的投影更宽、更深，远侧更淡。
                draw_set_alpha(alpha * ps_live * (ps_i == 1 ? 0.30 : 0.15));
                draw_set_color(make_color_rgb(74, 24, 12));
                draw_ellipse(ps_x - ps_r * 1.20, ps_y + ps_r * 0.76,
                    ps_x + ps_r * 1.35, ps_y + ps_r * 1.16, false);

                // 球体背部暗面与右侧受光面，采用偏心光源，避免平面圆片感。
                draw_set_alpha(alpha * ps_live * 0.98);
                draw_set_color(make_color_rgb(104, 25, 12));
                draw_ellipse(ps_x - ps_r, ps_y - ps_r * ps_flat,
                    ps_x + ps_r, ps_y + ps_r * ps_flat, false);

                draw_set_color(make_color_rgb(179, 43, 13));
                draw_triangle(ps_x, ps_y - ps_r * ps_flat,
                    ps_x - ps_r, ps_y, ps_x, ps_y + ps_r * ps_flat, false);
                draw_set_color(make_color_rgb(255, 119, 22));
                draw_triangle(ps_x, ps_y - ps_r * ps_flat,
                    ps_x, ps_y + ps_r * ps_flat, ps_x + ps_r, ps_y, false);

                // 球体下右侧的暗部楔面，模拟厚度与球面转折。
                draw_set_color(make_color_rgb(137, 35, 12));
                draw_triangle(ps_x, ps_y + ps_r * ps_flat,
                    ps_x + ps_r, ps_y, ps_x + ps_r * 0.64,
                    ps_y + ps_r * 0.68, false);

                // 不规则偏心熔金亮斑，亮斑与暗面之间留出清晰的明暗交界。
                draw_set_color(make_color_rgb(255, 171, 42));
                draw_ellipse(ps_x - ps_r * 0.54, ps_y - ps_r * 0.55,
                    ps_x + ps_r * 0.34, ps_y + ps_r * 0.30, false);
                draw_set_color(make_color_rgb(255, 224, 116));
                draw_ellipse(ps_x - ps_r * 0.42, ps_y - ps_r * 0.47,
                    ps_x + ps_r * 0.02, ps_y + ps_r * 0.03, false);
                draw_set_color(make_color_rgb(255, 250, 211));
                draw_ellipse(ps_x - ps_r * 0.34, ps_y - ps_r * 0.43,
                    ps_x - ps_r * 0.08, ps_y - ps_r * 0.12, false);

                // 球面经纬弧线必须贴合椭圆曲率，不画成穿过球体的直线。
                draw_set_alpha(alpha * ps_live * 0.72);
                draw_set_color(make_color_rgb(255, 224, 145));
                draw_line_width(ps_x - ps_r * 0.62, ps_y + ps_r * 0.10,
                    ps_x - ps_r * 0.36, ps_y + ps_r * 0.25, max(0.7, ps_scale * 1.0));
                draw_line_width(ps_x - ps_r * 0.36, ps_y + ps_r * 0.25,
                    ps_x + ps_r * 0.10, ps_y + ps_r * 0.29, max(0.7, ps_scale * 1.0));
                draw_line_width(ps_x + ps_r * 0.10, ps_y + ps_r * 0.29,
                    ps_x + ps_r * 0.55, ps_y + ps_r * 0.08, max(0.7, ps_scale * 1.0));

                // 火舌从球体背面绕出，再贴着球面向上卷；远侧火舌更短更暗。
                for (var ps_j = 0; ps_j < 4; ps_j++)
                {
                    var ps_ang = -145 + ps_j * 43 + sin(ps_p * 8 + ps_i + ps_j) * 5;
                    var ps_len = (17 + (ps_j mod 2) * 8) * ps_scale;
                    var ps_bx = ps_x + lengthdir_x(ps_r * 0.68, ps_ang);
                    var ps_by = ps_y + lengthdir_y(ps_r * ps_flat * 0.68, ps_ang);
                    var ps_mx = ps_bx + lengthdir_x(ps_len * 0.46, ps_ang - 24);
                    var ps_my = ps_by + lengthdir_y(ps_len * 0.46, ps_ang - 24) - 4 * ps_scale;
                    var ps_tx = ps_bx + lengthdir_x(ps_len, ps_ang - 39);
                    var ps_ty = ps_by + lengthdir_y(ps_len, ps_ang - 39) - 7 * ps_scale;
                    draw_set_alpha(alpha * ps_live * (ps_i == 1 ? 0.92 : 0.66));
                    draw_set_color(make_color_rgb(139, 31, 10));
                    draw_triangle(ps_bx - 3 * ps_scale, ps_by + 2 * ps_scale,
                        ps_mx + 2 * ps_scale, ps_my + 2 * ps_scale, ps_tx, ps_ty, false);
                    draw_set_color(make_color_rgb(255, 111, 20));
                    draw_triangle(ps_bx - 1.5 * ps_scale, ps_by,
                        ps_mx, ps_my, ps_tx, ps_ty, false);
                    draw_set_color(make_color_rgb(255, 220, 119));
                    draw_line_width(ps_bx, ps_by, ps_mx, ps_my, max(0.7, 1.8 * ps_scale));
                    draw_line_width(ps_mx, ps_my, ps_tx, ps_ty, max(0.5, 0.8 * ps_scale));
                }

                // 球体边缘的少量熔屑也按景深缩放。
                for (var ps_k = 0; ps_k < 3; ps_k++)
                {
                    var ps_a = ps_k * 112 + ps_p * 92 + ps_i * 37;
                    var ps_rr = ps_r + 5 * ps_scale + ps_k * 2 * ps_scale;
                    var ps_sx = ps_x + lengthdir_x(ps_rr, ps_a);
                    var ps_sy = ps_y + lengthdir_y(ps_rr * 0.72, ps_a) - ps_k * 2 * ps_scale;
                    draw_set_alpha(alpha * ps_live * 0.72);
                    draw_set_color(ps_k == 0 ? make_color_rgb(255, 241, 185) : make_color_rgb(255, 145, 43));
                    draw_circle(ps_sx, ps_sy, max(0.7, (1.1 + (ps_k mod 2)) * ps_scale), false);
                }
            }
        }
        break;

        case "palm_sun_release":
        {
            // 掌中微日释放：胸前三枚微日先压缩聚亮，再分层爆开，最后留下向外扩散的熔金余烬。
            var pr_p = clamp(t, 0, 1);
            var pr_gather = clamp(pr_p / 0.22, 0, 1);
            var pr_flash = clamp((pr_p - 0.18) / 0.18, 0, 1);
            var pr_burst = clamp((pr_p - 0.34) / 0.42, 0, 1);
            var pr_tail = clamp((pr_p - 0.72) / 0.28, 0, 1);
            var pr_live = 1 - pr_tail;

            // 一次短促的胸前闪光，随后向外扩张；不是贴在角色身上的光圈。
            if (pr_p < 0.46)
            {
                var pr_flash_r = 10 + pr_flash * 72;
                draw_set_alpha(alpha * (1 - pr_flash) * 0.52);
                draw_set_color(make_color_rgb(255, 191, 78));
                draw_ellipse(fx.tx - pr_flash_r * 0.78, fx.ty - 123 - pr_flash_r * 0.20,
                    fx.tx + pr_flash_r * 0.78, fx.ty - 123 + pr_flash_r * 0.20, false);
                draw_set_alpha(alpha * (1 - pr_flash) * 0.9);
                draw_set_color(make_color_rgb(255, 239, 174));
                draw_circle(fx.tx, fx.ty - 123, 4 + pr_flash * 9, false);
            }

            // 远侧、侧后方、近侧中央依次绘制，球体尺寸和高度均体现景深。
            for (var pr_order = 0; pr_order < 3; pr_order++)
            {
                var pr_i = (pr_order == 0) ? 0 : ((pr_order == 1) ? 2 : 1);
                var pr_scale = (pr_i == 1) ? 1.28 : ((pr_i == 0) ? 0.68 : 0.84);
                var pr_depth_y = (pr_i == 1) ? 8 : ((pr_i == 0) ? -8 : -2);
                var pr_side = pr_i - 1;
                var pr_x = fx.tx + pr_side * (42 + pr_burst * 34);
                var pr_y = fx.ty - 118 + pr_depth_y - pr_gather * 8
                    + sin(pr_p * 12 + pr_i * 2.1) * (1 + pr_scale * 2);
                var pr_expand = 1 + pr_burst * (0.28 + (pr_i == 1 ? 0.10 : 0));
                var pr_r = (13 + pr_flash * 4 + pr_burst * 17) * pr_scale * pr_expand;
                var pr_flat = 0.70;

                // 后方投影与热晕，近侧更浓，远侧更淡。
                draw_set_alpha(alpha * pr_live * (pr_i == 1 ? 0.34 : 0.15));
                draw_set_color(make_color_rgb(74, 20, 9));
                draw_ellipse(pr_x - pr_r * 1.30, pr_y + pr_r * 0.70,
                    pr_x + pr_r * 1.42, pr_y + pr_r * 1.18, false);
                draw_set_alpha(alpha * pr_live * 0.12);
                draw_set_color(make_color_rgb(255, 100, 22));
                draw_ellipse(pr_x - pr_r * 1.72, pr_y - pr_r * 0.86,
                    pr_x + pr_r * 1.72, pr_y + pr_r * 1.02, false);

                // 球体暗背面、受光正面、侧面楔形厚度。
                draw_set_alpha(alpha * pr_live * 0.98);
                draw_set_color(make_color_rgb(105, 24, 10));
                draw_ellipse(pr_x - pr_r, pr_y - pr_r * pr_flat,
                    pr_x + pr_r, pr_y + pr_r * pr_flat, false);
                draw_set_color(make_color_rgb(181, 39, 10));
                draw_triangle(pr_x, pr_y - pr_r * pr_flat,
                    pr_x - pr_r, pr_y, pr_x, pr_y + pr_r * pr_flat, false);
                draw_set_color(make_color_rgb(255, 125, 20));
                draw_triangle(pr_x, pr_y - pr_r * pr_flat,
                    pr_x, pr_y + pr_r * pr_flat, pr_x + pr_r, pr_y, false);
                draw_set_color(make_color_rgb(137, 31, 9));
                draw_triangle(pr_x, pr_y + pr_r * pr_flat,
                    pr_x + pr_r, pr_y, pr_x + pr_r * 0.64,
                    pr_y + pr_r * 0.70, false);

                // 熔金核心从球体偏左上方亮起，形成清晰的球面光照方向。
                draw_set_color(make_color_rgb(255, 174, 39));
                draw_ellipse(pr_x - pr_r * 0.58, pr_y - pr_r * 0.56,
                    pr_x + pr_r * 0.30, pr_y + pr_r * 0.30, false);
                draw_set_color(make_color_rgb(255, 226, 119));
                draw_ellipse(pr_x - pr_r * 0.42, pr_y - pr_r * 0.47,
                    pr_x + pr_r * 0.02, pr_y + pr_r * 0.03, false);
                draw_set_color(make_color_rgb(255, 251, 216));
                draw_ellipse(pr_x - pr_r * 0.34, pr_y - pr_r * 0.43,
                    pr_x - pr_r * 0.10, pr_y - pr_r * 0.15, false);

                // 球面裂纹在爆发时向外张开，亮线沿着弧面而非直穿球心。
                draw_set_alpha(alpha * pr_live * (0.55 + pr_burst * 0.35));
                draw_set_color(make_color_rgb(255, 232, 150));
                draw_line_width(pr_x - pr_r * 0.62, pr_y + pr_r * 0.08,
                    pr_x - pr_r * 0.28, pr_y + pr_r * 0.26, max(0.7, 1.1 * pr_scale));
                draw_line_width(pr_x - pr_r * 0.28, pr_y + pr_r * 0.26,
                    pr_x + pr_r * 0.12, pr_y + pr_r * 0.29, max(0.7, 1.1 * pr_scale));
                draw_line_width(pr_x + pr_r * 0.12, pr_y + pr_r * 0.29,
                    pr_x + pr_r * 0.53, pr_y + pr_r * 0.06, max(0.7, 1.1 * pr_scale));

                // 每枚微日伸出不同长度的弯曲焰片：先向外张开，再向上翻卷。
                for (var pr_j = 0; pr_j < 8; pr_j++)
                {
                    var pr_a = pr_j * 45 + pr_i * 19 - 90;
                    var pr_len = (9 + (pr_j mod 3) * 7 + pr_burst * 23) * pr_scale;
                    var pr_bx = pr_x + lengthdir_x(pr_r * 0.78, pr_a);
                    var pr_by = pr_y + lengthdir_y(pr_r * pr_flat * 0.78, pr_a);
                    var pr_curve = sin(pr_p * 15 + pr_j * 1.7 + pr_i) * 8 * pr_scale;
                    var pr_mx = pr_x + lengthdir_x(pr_r + pr_len * 0.52, pr_a - 15)
                        + lengthdir_x(pr_curve, pr_a + 90);
                    var pr_my = pr_y + lengthdir_y(pr_r * 0.52 + pr_len * 0.48, pr_a - 15)
                        - 5 * pr_scale;
                    var pr_tx = pr_x + lengthdir_x(pr_r + pr_len, pr_a - 27)
                        + lengthdir_x(pr_curve * 1.35, pr_a + 90);
                    var pr_ty = pr_y + lengthdir_y(pr_r * 0.52 + pr_len, pr_a - 27)
                        - 8 * pr_scale;

                    draw_set_alpha(alpha * pr_burst * pr_live * (pr_i == 1 ? 0.94 : 0.60));
                    draw_set_color(make_color_rgb(139, 30, 8));
                    draw_triangle(pr_bx - 3 * pr_scale, pr_by + 3 * pr_scale,
                        pr_mx + 4 * pr_scale, pr_my + 2 * pr_scale, pr_tx, pr_ty, false);
                    draw_set_color(make_color_rgb(255, 112, 17));
                    draw_triangle(pr_bx, pr_by, pr_mx, pr_my, pr_tx, pr_ty, false);
                    draw_set_color(make_color_rgb(255, 224, 125));
                    draw_line_width(pr_bx, pr_by, pr_mx, pr_my, max(0.7, 1.8 * pr_scale));
                    draw_line_width(pr_mx, pr_my, pr_tx, pr_ty, max(0.5, 0.8 * pr_scale));
                }

                // 爆发后的小型熔屑向外飞散，远侧颗粒更小、透明度更低。
                for (var pr_k = 0; pr_k < 4; pr_k++)
                {
                    var pr_a2 = pr_k * 91 + pr_i * 33 + pr_p * 245;
                    var pr_dist = pr_r + 8 * pr_scale + pr_burst * (24 + pr_k * 7) * pr_scale;
                    var pr_sx = pr_x + lengthdir_x(pr_dist, pr_a2);
                    var pr_sy = pr_y + lengthdir_y(pr_dist * 0.72, pr_a2) - pr_burst * 8 * pr_scale;
                    draw_set_alpha(alpha * pr_burst * pr_live * (pr_i == 1 ? 0.88 : 0.52));
                    draw_set_color(pr_k mod 2 == 0
                        ? make_color_rgb(255, 239, 174) : make_color_rgb(255, 135, 34));
                    draw_circle(pr_sx, pr_sy, max(0.7, (1.2 + (pr_k mod 2)) * pr_scale), false);
                }
            }

            // 三层不同高度的热压波从胸前推出；只作空间扩散，不画成平面大圆环。
            for (var pr_w = 0; pr_w < 3; pr_w++)
            {
                var pr_wr = 18 + pr_w * 18 + pr_burst * (36 + pr_w * 12);
                var pr_wy = fx.ty - 121 - pr_w * 10 - pr_burst * (pr_w * 3);
                draw_set_alpha(alpha * pr_burst * pr_live * (0.34 - pr_w * 0.08));
                draw_set_color(pr_w == 0 ? make_color_rgb(255, 222, 137) : make_color_rgb(255, 131, 35));
                draw_ellipse(fx.tx - pr_wr, pr_wy - 3 - pr_burst * 5,
                    fx.tx + pr_wr, pr_wy + 3 + pr_burst * 5, false);
            }

            // 最后留下向上飘散的金红余烬，结束时自然淡出。
            for (var pr_e = 0; pr_e < 12; pr_e++)
            {
                var pr_ea = pr_e * 30 + 17;
                var pr_er = 34 + pr_burst * 74 + sin(pr_p * 9 + pr_e) * 5;
                var pr_ex = fx.tx + lengthdir_x(pr_er, pr_ea);
                var pr_ey = fx.ty - 116 + lengthdir_y(pr_er * 0.62, pr_ea) - pr_burst * 18;
                draw_set_alpha(alpha * pr_burst * pr_live * 0.62);
                draw_set_color(pr_e mod 3 == 0
                    ? make_color_rgb(255, 244, 190) : make_color_rgb(255, 145, 45));
                draw_circle(pr_ex, pr_ey, 1 + (pr_e mod 3) * 0.45, false);
            }
        }
        break;

        case "fireball_enhance":
        {
            // 火球强化：外圈火舌被吸入核心，火焰分层卷曲，不使用等距圆点。
            var enhance_p=clamp(t,0,1);
            var enhance_fade=clamp((enhance_p-0.8)/0.2,0,1);
            var enhance_cols=[make_color_rgb(190,45,18),make_color_rgb(245,85,20),
                make_color_rgb(255,155,35),make_color_rgb(255,220,105),make_color_rgb(255,248,205)];
            var enhance_cx=fx.tx+34;
            var enhance_cy=fx.ty-22;
            for (var enhance_i=0;enhance_i<9;enhance_i++)
            {
                var enhance_a=enhance_i*40+enhance_p*(enhance_i mod 2==0?205:-165);
                var enhance_r=lerp(104+(enhance_i mod 3)*7,18,enhance_p);
                var enhance_x=enhance_cx+lengthdir_x(enhance_r,enhance_a);
                var enhance_y=enhance_cy+lengthdir_y(enhance_r*0.68,enhance_a);
                var enhance_bend=sin(enhance_p*13+enhance_i*2.1)*12;
                var enhance_mid_x=lerp(enhance_x,enhance_cx,0.48)+lengthdir_x(enhance_bend,enhance_a+90);
                var enhance_mid_y=lerp(enhance_y,enhance_cy,0.48)+lengthdir_y(enhance_bend*0.65,enhance_a+90);
                draw_set_alpha(alpha*(1-enhance_fade)*0.2);
                draw_set_color(enhance_cols[1]);
                draw_line_width(enhance_x,enhance_y,enhance_mid_x,enhance_mid_y,10+(enhance_i mod 3)*2);
                draw_set_alpha(alpha*(1-enhance_fade)*0.88);
                draw_set_color(enhance_cols[1+(enhance_i mod 3)]);
                draw_line_width(enhance_x,enhance_y,enhance_mid_x,enhance_mid_y,3.5+(enhance_i mod 2));
                draw_set_color(enhance_cols[3]);
                draw_line_width(enhance_x,enhance_y,enhance_mid_x,enhance_mid_y,1);
                draw_set_color(enhance_cols[0]);
                draw_line_width(enhance_mid_x,enhance_mid_y,enhance_cx,enhance_cy,2.2);
                var enhance_spark_a=enhance_a+75+sin(t*17+enhance_i)*18;
                draw_set_alpha(alpha*(1-enhance_fade)*0.72);
                draw_set_color(enhance_cols[2]);
                draw_line_width(enhance_mid_x,enhance_mid_y,
                    enhance_mid_x+lengthdir_x(12,enhance_spark_a),
                    enhance_mid_y+lengthdir_y(8,enhance_spark_a),1.6);
            }
            // 偏心白热点、熔金外层与不规则短火舌。
            draw_set_alpha(alpha*(1-enhance_fade)*0.24);
            draw_set_color(enhance_cols[0]);
            draw_circle(enhance_cx,enhance_cy,31+sin(t*21)*4,false);
            draw_set_alpha(alpha*(1-enhance_fade)*0.9);
            draw_set_color(enhance_cols[2]);
            draw_circle(enhance_cx,enhance_cy,22+sin(t*17)*2,false);
            draw_set_color(enhance_cols[3]);
            draw_circle(enhance_cx-5,enhance_cy-5,13,false);
            draw_set_color(enhance_cols[4]);
            draw_circle(enhance_cx-8,enhance_cy-8,6,false);
            for (var enhance_k=0;enhance_k<5;enhance_k++)
            {
                var enhance_flame_a=enhance_k*67+t*92;
                var enhance_flame_len=19+(enhance_k mod 3)*8+sin(t*18+enhance_k)*5;
                draw_set_alpha(alpha*(1-enhance_fade)*0.82);
                draw_set_color(enhance_cols[1+(enhance_k mod 3)]);
                draw_line_width(enhance_cx+lengthdir_x(17,enhance_flame_a),
                    enhance_cy+lengthdir_y(13,enhance_flame_a),
                    enhance_cx+lengthdir_x(enhance_flame_len,enhance_flame_a+8),
                    enhance_cy+lengthdir_y(enhance_flame_len*0.72,enhance_flame_a+8),3.2);
            }
        }
        break;


        case "wind_draw":
        {
            // 风刃抽取：数道细长风羽从牌堆方向飞向角色。
            var winddraw_p = clamp(t, 0, 1);
            var winddraw_fade = clamp((winddraw_p - 0.82) / 0.18, 0, 1);
            for (var winddraw_i = 0; winddraw_i < 5; winddraw_i++)
            {
                var winddraw_start_x = room_width * 0.12 + winddraw_i * 9;
                var winddraw_start_y = room_height * 0.88;
                var winddraw_x = lerp(winddraw_start_x, fx.tx, winddraw_p);
                var winddraw_y = lerp(winddraw_start_y, fx.ty - 18, winddraw_p)
                    - sin(winddraw_p * 180) * (45 + winddraw_i * 5);
                var winddraw_a = point_direction(winddraw_start_x, winddraw_start_y, fx.tx, fx.ty - 18);
                draw_set_alpha(alpha * (1 - winddraw_fade));
                draw_set_color(make_color_rgb(105, 220, 245));
                draw_line_width(winddraw_x, winddraw_y,
                    winddraw_x - lengthdir_x(54, winddraw_a + 90),
                    winddraw_y - lengthdir_y(27, winddraw_a + 90), 13);
                draw_set_color(c_white);
                draw_line_width(winddraw_x, winddraw_y,
                    winddraw_x - lengthdir_x(28, winddraw_a + 90),
                    winddraw_y - lengthdir_y(27, winddraw_a + 90), 3.5);
            }
        }
        break;

        case "wind_wall":
        {
            // 风墙：不均匀的青蓝风幕层层卷起；主风脊、细丝、碎羽各自有不同节奏。
            var wall_p = clamp(t, 0, 1);
            var wall_rise = clamp(wall_p / 0.34, 0, 1);
            var wall_fade = clamp((wall_p - 0.76) / 0.24, 0, 1);
            var wall_cols = [make_color_rgb(55, 155, 205), make_color_rgb(105, 220, 235),
                make_color_rgb(185, 245, 240), make_color_rgb(105, 175, 225)];
            for (var wall_i = 0; wall_i < 9; wall_i++)
            {
                var wall_u = wall_i / 8;
                var wall_x = fx.tx - 82 + wall_u * 164;
                var wall_h = 58 + (wall_i mod 4) * 17 + sin(t * 13 + wall_i) * 7;
                var wall_phase = t * (17 + wall_i mod 3 * 3) + wall_i * 1.13;
                var wall_prev_x = wall_x + sin(wall_phase) * 12;
                var wall_prev_y = fx.ty + 30;
                for (var wall_j = 1; wall_j <= 8; wall_j++)
                {
                    var wall_v = wall_j / 8;
                    var wall_x2 = wall_x + sin(wall_phase + wall_v * 4.2) * (8 + wall_v * 12)
                        + sin(wall_v * pi) * (wall_i mod 2 == 0 ? -9 : 9);
                    var wall_y2 = fx.ty + 30 - wall_h * wall_rise * wall_v;
                    draw_set_alpha(alpha * (1 - wall_fade) * (0.12 + 0.36 * (1 - wall_v)));
                    draw_set_color(wall_cols[wall_i mod 4]);
                    draw_line_width(wall_prev_x, wall_prev_y, wall_x2, wall_y2,
                        (11 - wall_v * 9) * (0.65 + (wall_i mod 3) * 0.18));
                    draw_set_alpha(alpha * (1 - wall_fade) * (0.35 + 0.35 * (1 - wall_v)));
                    draw_set_color(wall_i mod 3 == 0 ? c_white : wall_cols[(wall_i + 1) mod 4]);
                    draw_line_width(wall_prev_x + 2, wall_prev_y, wall_x2 + 2, wall_y2,
                        1 + (wall_i mod 2));
                    wall_prev_x = wall_x2;
                    wall_prev_y = wall_y2;
                }
            }
            // 横向掠过的细风丝与断续气泡，避免整面风墙像一排等距柱子。
            for (var wall_k = 0; wall_k < 13; wall_k++)
            {
                var wall_y = fx.ty - 58 + (wall_k mod 5) * 19 + sin(t * 16 + wall_k * 2) * 5;
                var wall_x = fx.tx - 92 + ((t * 95 + wall_k * 31) mod 184);
                draw_set_alpha(alpha * (1 - wall_fade) * (0.3 + (wall_k mod 3) * 0.16));
                draw_set_color(wall_k mod 4 == 0 ? c_white : wall_cols[wall_k mod 4]);
                draw_circle(wall_x, wall_y, 1.2 + (wall_k mod 3), false);
            }
        }
        break;

        case "lava_ward":
        {
            // 熔岩加护：大小、形状不一的玄黑岩甲浮在周身，裂缝内部有分段流动的熔光。
            var lava_p = clamp(t, 0, 1);
            var lava_fade = clamp((lava_p - 0.78) / 0.22, 0, 1);
            var lava_cols = [make_color_rgb(65, 48, 48), make_color_rgb(105, 58, 43),
                make_color_rgb(130, 72, 48), make_color_rgb(78, 61, 58)];
            for (var lava_i = 0; lava_i < 8; lava_i++)
            {
                var lava_a = lava_i * 45 + 18 + sin(t * 8 + lava_i) * 4;
                var lava_x = fx.tx + lengthdir_x(78 + (lava_i mod 3) * 7, lava_a);
                var lava_y = fx.ty - 8 + lengthdir_y(68 + (lava_i mod 2) * 9, lava_a);
                var lava_w = 13 + (lava_i mod 3) * 4;
                var lava_h = 16 + (lava_i mod 4) * 4;
                var lava_breathe = 0.72 + 0.28 * sin(t * 12 + lava_i * 1.7);
                draw_set_alpha(alpha * (1 - lava_fade) * 0.88);
                draw_set_color(make_color_rgb(35, 30, 32));
                draw_ellipse(lava_x - lava_w - 3, lava_y - lava_h - 3,
                    lava_x + lava_w + 3, lava_y + lava_h + 3, false);
                draw_set_color(lava_cols[lava_i mod 4]);
                draw_ellipse(lava_x - lava_w, lava_y - lava_h,
                    lava_x + lava_w, lava_y + lava_h, false);
                // 不对称裂纹：每块岩甲有不同走向和长度。
                var lava_crack_x = lava_x + sin(lava_i * 17) * 3;
                var lava_crack_y = lava_y - lava_h * 0.55;
                draw_set_alpha(alpha * (1 - lava_fade) * lava_breathe);
                draw_set_color(make_color_rgb(225, 91 + (lava_i mod 3) * 24, 35));
                draw_line_width(lava_crack_x, lava_crack_y, lava_x - 2, lava_y - 1, 3.4);
                draw_line_width(lava_x - 2, lava_y - 1, lava_x + 3 + (lava_i mod 2) * 3, lava_y + lava_h * 0.58, 2.8);
                draw_set_color(make_color_rgb(255, 190 + (lava_i mod 2) * 35, 95));
                draw_line_width(lava_crack_x, lava_crack_y, lava_x - 2, lava_y - 1, 0.8);
                draw_set_alpha(alpha * (1 - lava_fade) * 0.55);
                draw_set_color(make_color_rgb(255, 125, 45));
                draw_circle(lava_x + lengthdir_x(lava_w + 5, lava_a + 35),
                    lava_y + lengthdir_y(lava_h + 4, lava_a + 35), 1.5 + (lava_i mod 2), false);
            }
            // 岩甲之间只留下零散熔丝，不形成完整的同心光圈。
            for (var lava_j = 0; lava_j < 11; lava_j++)
            {
                var lava_a2 = lava_j * 32.7 + t * 38;
                var lava_r2 = 79 + (lava_j mod 3) * 7;
                var lava_sx = fx.tx + lengthdir_x(lava_r2, lava_a2);
                var lava_sy = fx.ty - 3 + lengthdir_y(lava_r2 * 0.72, lava_a2);
                draw_set_alpha(alpha * (1 - lava_fade) * 0.55);
                draw_set_color(lava_j mod 4 == 0 ? make_color_rgb(255, 210, 125) : make_color_rgb(225, 105, 48));
                draw_circle(lava_sx, lava_sy, 2.6 + (lava_j mod 3) * 1.2, false);
            }
        }
        break;

        case "wind_step":
        {
            // 疾风步：明确表现向前疾掠的风压，不使用旋转方块、矩形光片或环绕光圈。
            // 风从角色身后压来，分成远侧、贴身主风带和近侧掠风，形成前后遮挡。
            var step_p = clamp(t, 0, 1);
            var step_fade = 1 - clamp((step_p - 0.78) / 0.22, 0, 1);
            var step_flow = step_p * 190;

            // 远侧风带：从身后高处掠过肩背，线条细、透明度低。
            for (var step_back = 0; step_back < 2; step_back++)
            {
                var step_prev_bx = 0;
                var step_prev_by = 0;
                for (var step_seg_b = 0; step_seg_b <= 30; step_seg_b++)
                {
                    var step_u_b = step_seg_b / 30;
                    var step_x_b = fx.tx - 126 + step_u_b * 245;
                    var step_wave_b = sin(step_u_b * 180 + step_flow + step_back * 74);
                    var step_y_b = fx.ty - 66 - step_back * 25
                        + sin(step_u_b * pi) * (step_back == 0 ? -31 : 24)
                        + step_wave_b * (5 + step_back * 2);
                    var step_taper_b = sin(step_u_b * pi);
                    if (step_seg_b > 0)
                    {
                        draw_set_alpha(alpha * step_fade * step_taper_b * 0.32);
                        draw_set_color(make_color_rgb(55, 143, 174));
                        draw_line_width(step_prev_bx, step_prev_by, step_x_b, step_y_b,
                            1.2 + step_taper_b * 3.2);
                        draw_set_alpha(alpha * step_fade * step_taper_b * 0.45);
                        draw_set_color(make_color_rgb(174, 235, 239));
                        draw_line_width(step_prev_bx, step_prev_by - 1, step_x_b, step_y_b - 1, 0.9);
                    }
                    step_prev_bx = step_x_b;
                    step_prev_by = step_y_b;
                }
            }

            // 两道主风带：宽面先掠过身体，再向前收束成锋利的风梢。
            for (var step_ribbon = 0; step_ribbon < 2; step_ribbon++)
            {
                var step_prev_x = 0;
                var step_prev_y = 0;
                var step_offset = (step_ribbon == 0) ? -27 : 34;
                for (var step_seg = 0; step_seg <= 38; step_seg++)
                {
                    var step_u = step_seg / 38;
                    var step_x = fx.tx - 143 + step_u * 282;
                    var step_wave = sin(step_u * pi * 2 + step_flow * 0.035 + step_ribbon * 1.7);
                    var step_arc = sin(step_u * pi);
                    var step_y = fx.ty + step_offset
                        + (step_ribbon == 0 ? -1 : 1) * step_arc * 34
                        + step_wave * 8;
                    var step_width = sin(step_u * pi);
                    var step_depth_alpha = (step_ribbon == 0) ? 0.76 : 0.92;

                    if (step_seg > 0)
                    {
                        // 深色风体给出厚度，亮色内层只沿风带一侧掠过。
                        draw_set_alpha(alpha * step_fade * step_width * step_depth_alpha);
                        draw_set_color(step_ribbon == 0
                            ? make_color_rgb(39, 133, 166)
                            : make_color_rgb(52, 174, 197));
                        draw_line_width(step_prev_x, step_prev_y, step_x, step_y,
                            2.5 + step_width * (step_ribbon == 0 ? 13 : 17));

                        draw_set_alpha(alpha * step_fade * step_width * 0.78);
                        draw_set_color(step_ribbon == 0
                            ? make_color_rgb(103, 211, 222)
                            : make_color_rgb(133, 235, 235));
                        draw_line_width(step_prev_x, step_prev_y - 2.2,
                            step_x, step_y - 2.2, 1.2 + step_width * 4.1);

                        draw_set_alpha(alpha * step_fade * step_width * 0.68);
                        draw_set_color(make_color_rgb(229, 252, 248));
                        draw_line_width(step_prev_x, step_prev_y - 3.8,
                            step_x, step_y - 3.8, 0.7 + step_width * 1.3);
                    }
                    step_prev_x = step_x;
                    step_prev_y = step_y;
                }
            }

            // 近侧贴地风舌：从脚边向前扫出，强化疾行速度与地面掠过感。
            for (var step_low = 0; step_low < 3; step_low++)
            {
                var step_prev_lx = 0;
                var step_prev_ly = 0;
                for (var step_seg_l = 0; step_seg_l <= 26; step_seg_l++)
                {
                    var step_u_l = step_seg_l / 26;
                    var step_x_l = fx.tx - 112 + step_u_l * 225;
                    var step_y_l = fx.ty + 83 + step_low * 7
                        - sin(step_u_l * pi) * (18 + step_low * 5)
                        + sin(step_u_l * pi * 3 + step_flow * 0.025 + step_low) * 3;
                    var step_taper_l = sin(step_u_l * pi);
                    if (step_seg_l > 0)
                    {
                        draw_set_alpha(alpha * step_fade * step_taper_l * (0.38 - step_low * 0.07));
                        draw_set_color(step_low == 0
                            ? make_color_rgb(79, 190, 205)
                            : make_color_rgb(48, 139, 169));
                        draw_line_width(step_prev_lx, step_prev_ly, step_x_l, step_y_l,
                            1.0 + step_taper_l * (5 - step_low));
                        if (step_seg_l mod 5 == 0)
                        {
                            draw_set_alpha(alpha * step_fade * step_taper_l * 0.58);
                            draw_set_color(make_color_rgb(205, 245, 241));
                            draw_circle(step_x_l, step_y_l, 1.1 + step_low * 0.35, false);
                        }
                    }
                    step_prev_lx = step_x_l;
                    step_prev_ly = step_y_l;
                }
            }
        }
        break;

        case "wind_return":
        {
            // 风回：脚下的三维回风涡。风带绕脚踝盘旋时会抬升、俯冲，
            // 通过远近层、垂直起伏和前后遮挡感表现 Z 轴弧度，而非平面圆环。
            var return_p = clamp(t, 0, 1);
            var return_fade = 1 - clamp((return_p - 0.82) / 0.18, 0, 1);
            var return_cy = fx.ty + 91;
            var return_spin = return_p * 690;

            // 先画远侧风带：弧线从地面扬起，再越过脚踝上方，远侧透明且细。
            for (var return_back = 0; return_back < 2; return_back++)
            {
                var return_phase = return_back * 145 + 34;
                var return_prev_x = 0;
                var return_prev_y = 0;
                for (var return_seg = 0; return_seg <= 36; return_seg++)
                {
                    var return_u = return_seg / 36;
                    var return_a = return_spin + return_phase + return_u * 292;
                    var return_r = lerp(126, 62, return_u) + sin(return_u * pi) * 9;
                    var return_depth = sin(return_a);
                    var return_lift = 17 + 30 * (0.5 + 0.5 * cos(return_a * 2 + return_back * 62));
                    var return_x = fx.tx + lengthdir_x(return_r, return_a);
                    var return_y = return_cy + lengthdir_y(18 + 5 * sin(return_a * 2), return_a)
                        - return_lift;
                    if (return_seg > 0)
                    {
                        var return_depth_alpha = 0.22 + 0.12 * (1 - return_depth);
                        var return_taper = sin(return_u * pi);
                        draw_set_alpha(alpha * return_fade * return_depth_alpha * return_taper);
                        draw_set_color(return_back == 0 ? make_color_rgb(57, 143, 174) : make_color_rgb(89, 181, 195));
                        draw_line_width(return_prev_x, return_prev_y, return_x, return_y,
                            1.1 + return_taper * 2.0);
                        if (return_seg mod 3 == 0)
                        {
                            draw_set_alpha(alpha * return_fade * return_depth_alpha * return_taper * 0.72);
                            draw_set_color(make_color_rgb(204, 238, 240));
                            draw_line_width(return_prev_x, return_prev_y - 0.8, return_x, return_y - 0.8, 0.8);
                        }
                    }
                    return_prev_x = return_x;
                    return_prev_y = return_y;
                }
            }

            // 近侧主风带：起伏幅度更大，前缘更亮更厚，像风从脚前掠过再卷向后方。
            for (var return_front = 0; return_front < 2; return_front++)
            {
                var return_phase2 = return_front * 168 + 8;
                var return_prev_x2 = 0;
                var return_prev_y2 = 0;
                for (var return_seg2 = 0; return_seg2 <= 42; return_seg2++)
                {
                    var return_u2 = return_seg2 / 42;
                    var return_a2 = return_spin + return_phase2 + return_u2 * 318;
                    var return_r2 = lerp(139, 47, return_u2) + sin(return_u2 * pi) * 13;
                    var return_depth2 = sin(return_a2);
                    var return_lift2 = 12 + 42 * (0.5 + 0.5 * cos(return_a2 * 2 + return_front * 47));
                    var return_x2 = fx.tx + lengthdir_x(return_r2, return_a2);
                    var return_y2 = return_cy + lengthdir_y(23 + 7 * sin(return_a2 * 2 + 28), return_a2)
                        - return_lift2;
                    if (return_seg2 > 0)
                    {
                        var return_taper2 = sin(return_u2 * pi);
                        var return_near_alpha = 0.30 + 0.28 * max(0, return_depth2);
                        draw_set_alpha(alpha * return_fade * return_taper2 * return_near_alpha);
                        draw_set_color(return_front == 0 ? make_color_rgb(66, 166, 194) : make_color_rgb(105, 205, 215));
                        draw_line_width(return_prev_x2, return_prev_y2, return_x2, return_y2,
                            1.5 + return_taper2 * 3.0);
                        draw_set_alpha(alpha * return_fade * return_taper2 * (0.48 + 0.34 * max(0, return_depth2)));
                        draw_set_color(make_color_rgb(224, 249, 248));
                        draw_line_width(return_prev_x2, return_prev_y2 - 1.1, return_x2, return_y2 - 1.1, 1.0);
                    }
                    return_prev_x2 = return_x2;
                    return_prev_y2 = return_y2;
                }
            }

            // 从地面卷起的短风舌，尾端贴地、前端扬起，进一步强调高度变化。
            for (var return_lift_i = 0; return_lift_i < 4; return_lift_i++)
            {
                var return_la = return_spin + return_lift_i * 90 + 18;
                var return_lx = fx.tx + lengthdir_x(108, return_la);
                var return_ly = return_cy + lengthdir_y(15, return_la);
                var return_ltx = fx.tx + lengthdir_x(59, return_la + 68);
                var return_lty = return_cy - 39 + lengthdir_y(11, return_la + 68);
                var return_mx = lerp(return_lx, return_ltx, 0.52) + lengthdir_x(12, return_la + 90);
                var return_my = lerp(return_ly, return_lty, 0.52) - 18;
                draw_set_alpha(alpha * return_fade * 0.34);
                draw_set_color(make_color_rgb(70, 164, 190));
                draw_line_width(return_lx, return_ly, return_mx, return_my, 3.0);
                draw_line_width(return_mx, return_my, return_ltx, return_lty, 1.4);
                draw_set_alpha(alpha * return_fade * 0.72);
                draw_set_color(make_color_rgb(222, 247, 247));
                draw_line_width(return_lx + 1, return_ly - 1, return_mx, return_my - 1, 0.9);
            }

            // 地面接触点只有极细的断续掠影，不铺成大块椭圆。
            for (var return_ground = 0; return_ground < 6; return_ground++)
            {
                var return_ga = return_spin + return_ground * 60;
                var return_gx = fx.tx + lengthdir_x(82 + (return_ground mod 2) * 22, return_ga);
                var return_gy = return_cy + lengthdir_y(13, return_ga);
                draw_set_alpha(alpha * return_fade * 0.24);
                draw_set_color(make_color_rgb(125, 206, 215));
                draw_line_width(return_gx - 8, return_gy, return_gx + 8, return_gy - 1, 1.1);
            }
        }
        break;

        case "wind_shield":
        {
            // 狂风·凝盾：消耗风刃后，风流在身前快速叠成旋转护盾。
            var shield_p = clamp(t, 0, 1);
            var shield_fade = clamp((shield_p - 0.76) / 0.24, 0, 1);
            for (var shield_i = 0; shield_i < 3; shield_i++)
            {
                var shield_a = shield_p * 330 + shield_i * 120;
                var shield_x = fx.tx + lengthdir_x(64, shield_a);
                var shield_y = fx.ty - 8 + lengthdir_y(48, shield_a);
                draw_set_alpha(alpha * (1 - shield_fade) * 0.65);
                draw_set_color(make_color_rgb(55, 190, 225));
                draw_circle(shield_x, shield_y, 25, true);
                draw_set_color(c_white);
                draw_circle(shield_x, shield_y, 12, true);
            }
            draw_set_alpha(alpha * (1 - shield_fade) * 0.45);
            draw_set_color(make_color_rgb(85, 220, 245));
            draw_circle(fx.tx, fx.ty - 8, 78, true);
        }
        break;

        case "wind_feather":
        {
            // 狂风·流羽：每片羽毛都有羽轴、羽片、分叉羽枝和不对称缺口。
            var feather_p = clamp(t, 0, 1);
            var feather_fade = clamp((feather_p - 0.78) / 0.22, 0, 1);
            var feather_cols = [make_color_rgb(75, 170, 205), make_color_rgb(115, 220, 230),
                make_color_rgb(190, 235, 235), make_color_rgb(225, 248, 245)];
            for (var feather_i = 0; feather_i < 7; feather_i++)
            {
                var feather_a = feather_i * 51.4 + feather_p * (feather_i mod 2 == 0 ? 82 : -67);
                var feather_r = 76 + sin(feather_p * 16 + feather_i * 1.7) * 12;
                var feather_x = fx.tx + lengthdir_x(feather_r, feather_a);
                var feather_y = fx.ty - 13 + lengthdir_y(feather_r * 0.68, feather_a);
                var feather_len = 48 + (feather_i mod 3) * 10;
                var feather_tip_x = feather_x + lengthdir_x(feather_len, feather_a + 90);
                var feather_tip_y = feather_y + lengthdir_y(feather_len * 0.58, feather_a + 90);
                var feather_col = feather_cols[feather_i mod 4];

                // 柔和羽片底色与两段不完全对称的外缘。
                draw_set_alpha(alpha * (1 - feather_fade) * 0.22);
                draw_set_color(feather_col);
                draw_line_width(feather_x, feather_y, feather_tip_x, feather_tip_y, 19 + (feather_i mod 2) * 4);
                draw_set_alpha(alpha * (1 - feather_fade) * 0.8);
                draw_set_color(feather_col);
                draw_line_width(feather_x, feather_y, feather_tip_x, feather_tip_y, 6.2);
                // 羽轴由暗到亮，形成材质层次。
                draw_set_alpha(alpha * (1 - feather_fade) * 0.75);
                draw_set_color(make_color_rgb(55, 130, 165));
                draw_line_width(feather_x, feather_y, feather_tip_x, feather_tip_y, 2.6);
                draw_set_color(c_white);
                draw_line_width(feather_x + 1, feather_y, feather_tip_x, feather_tip_y, 1.3);

                for (var feather_v = 0; feather_v < 5; feather_v++)
                {
                    var feather_u = 0.18 + feather_v * 0.14;
                    var feather_bx = lerp(feather_x, feather_tip_x, feather_u);
                    var feather_by = lerp(feather_y, feather_tip_y, feather_u);
                    var feather_side = (feather_v mod 2 == 0) ? -1 : 1;
                    var feather_branch = 11 + (feather_v mod 3) * 3;
                    draw_set_alpha(alpha * (1 - feather_fade) * 0.62);
                    draw_set_color(feather_cols[(feather_i + feather_v + 1) mod 4]);
                    draw_line_width(feather_bx, feather_by,
                        feather_bx + lengthdir_x(feather_branch, feather_a + 90 + feather_side * 48),
                        feather_by + lengthdir_y(feather_branch * 0.65, feather_a + 90 + feather_side * 48), 2.2);
                }
                // 羽尖微光与少量脱落的细羽屑。
                draw_set_alpha(alpha * (1 - feather_fade) * 0.9);
                draw_set_color(c_white);
                draw_circle(feather_tip_x, feather_tip_y, 3.4, false);
                if (feather_i mod 2 == 0)
                {
                    var feather_drift = t * 22 + feather_i * 37;
                    draw_set_alpha(alpha * (1 - feather_fade) * 0.55);
                    draw_set_color(feather_cols[(feather_i + 2) mod 4]);
                    draw_line_width(feather_x + lengthdir_x(9, feather_a + feather_drift),
                        feather_y + lengthdir_y(6, feather_a + feather_drift),
                        feather_x + lengthdir_x(16, feather_a + feather_drift + 18),
                        feather_y + lengthdir_y(9, feather_a + feather_drift + 18), 1.2);
                }
            }
        }
        break;

        case "rock_bastion":
        {
            // 地岳·镇垒：岩盾强化时，额外石脊沿角色两侧拔地而起。
            var bastion_p = clamp(t, 0, 1);
            var bastion_fade = clamp((bastion_p - 0.78) / 0.22, 0, 1);
            for (var bastion_i = 0; bastion_i < 4; bastion_i++)
            {
                var bastion_side = (bastion_i < 2) ? -1 : 1;
                var bastion_x = fx.tx + bastion_side * (58 + (bastion_i mod 2) * 18);
                var bastion_h = (48 + (bastion_i mod 2) * 22) * clamp(bastion_p / 0.4, 0, 1);
                var bastion_y = fx.ty + 38 - bastion_h;
                draw_set_alpha(alpha * (1 - bastion_fade));
                draw_set_color(make_color_rgb(91, 102, 103));
                draw_triangle(bastion_x - 15, fx.ty + 38,
                    bastion_x, bastion_y, bastion_x + 17, fx.ty + 38, false);
                draw_set_color(make_color_rgb(171, 177, 162));
                draw_line_width(bastion_x, bastion_y + 5, bastion_x - 5, fx.ty + 25, 3);
                draw_set_color(make_color_rgb(224, 185, 112));
                draw_line_width(bastion_x, bastion_y + 16, bastion_x + 5, bastion_y + 29, 2);
            }
            draw_set_alpha(alpha * (1 - bastion_fade) * 0.32);
            draw_set_color(make_color_rgb(213, 174, 108));
            draw_circle(fx.tx, fx.ty + 30, 92, true);
        }
        break;

        case "rock_shield":
        {
            // 岩盾：从地面隆起一圈厚重的天然岩壁，左右包围角色并在头顶形成不规则石脊。
            // 以宽阔的多边形岩块和层叠断面构成实体感，避免细长矩形板与悬空感。
            var rock_p = clamp(t, 0, 1);
            var rock_rise = clamp(rock_p / 0.38, 0, 1);
            var rock_fade = clamp((rock_p - 0.82) / 0.18, 0, 1);
            var rock_a = alpha * (1 - rock_fade);
            var rock_cx = fx.tx;
            var rock_ground = fx.ty + 170;
            var rock_jolt = (rock_p < 0.38) ? sin(rock_p * 82) * (1 - rock_rise) * 4 : 0;

            // 地面先出现沉重的土尘与碎裂地脉，明确岩石从地面生长而非凭空出现。
            draw_set_alpha(rock_a * 0.48 * (1 - rock_rise * 0.35));
            draw_set_color(make_color_rgb(91, 77, 61));
            draw_ellipse(rock_cx - 92, rock_ground - 7, rock_cx + 92, rock_ground + 13, false);
            draw_set_alpha(rock_a * 0.8);
            draw_set_color(make_color_rgb(137, 119, 91));
            for (var crack_i = 0; crack_i < 9; crack_i++)
            {
                var crack_a = 194 + crack_i * 20;
                var crack_r = 25 + rock_rise * 62;
                var crack_x = rock_cx + lengthdir_x(crack_r, crack_a);
                var crack_y = rock_ground + lengthdir_y(crack_r * 0.22, crack_a);
                draw_line_width(rock_cx + lengthdir_x(12, crack_a), rock_ground,
                    crack_x, crack_y, 2 + (crack_i mod 2));
                draw_line_width(crack_x, crack_y,
                    crack_x + lengthdir_x(13, crack_a + 24),
                    crack_y + lengthdir_y(8, crack_a + 24), 1.5);
            }

            // 七段宽厚岩体沿角色两侧与后方排成弧形；中间留出人物轮廓，视觉上形成包围。
            for (var rock_i = 0; rock_i < 7; rock_i++)
            {
                var rock_side = rock_i - 3;
                var rock_x = rock_cx + rock_side * 27 + sin(rock_i * 41) * 5;
                var rock_width = (34 + (rock_i mod 3) * 8) * (rock_i == 3 ? 0.82 : 1);
                var rock_height = (132 + ((rock_i * 7) mod 4) * 15) * rock_rise;
                var rock_top = rock_ground - rock_height + rock_jolt;
                var rock_bottom = rock_ground + (rock_i mod 2) * 3;
                var rock_left = rock_x - rock_width;
                var rock_right = rock_x + rock_width;

                // 外层暗色体块：不规则顶部、略微外倾的侧面与厚重底座。
                var top_lx = rock_left + 8;
                var top_rx = rock_right - 7;
                var peak_x = rock_x + ((rock_i mod 2 == 0) ? -9 : 11);
                var peak_y = rock_top - (rock_i mod 3) * 5;
                draw_set_alpha(rock_a);
                draw_set_color(make_color_rgb(65 + rock_i * 2, 72 + (rock_i mod 3) * 4, 74 + (rock_i mod 2) * 5));
                draw_triangle(rock_left, rock_bottom, top_lx, peak_y + 17,
                    peak_x, peak_y, false);
                draw_triangle(rock_left, rock_bottom, peak_x, peak_y,
                    top_rx, peak_y + 11, false);
                draw_triangle(rock_left, rock_bottom, top_rx, peak_y + 11,
                    rock_right, rock_bottom - 5, false);

                // 内部岩层断面：多块不规则切面交叠，避免整块单色灰板。
                draw_set_color(make_color_rgb(105 + (rock_i mod 3) * 8, 111 + (rock_i mod 2) * 10, 108 + (rock_i mod 4) * 4));
                draw_triangle(top_lx + 3, peak_y + 18, peak_x - 4, peak_y + 5,
                    rock_x + 4, rock_bottom - 18, false);
                draw_set_color(make_color_rgb(133 + (rock_i mod 2) * 8, 137 + (rock_i mod 3) * 5, 127 + (rock_i mod 2) * 7));
                draw_triangle(peak_x - 4, peak_y + 5, top_rx - 2, peak_y + 13,
                    rock_x + 4, rock_bottom - 18, false);
                draw_set_color(make_color_rgb(78, 84, 83));
                draw_triangle(rock_x + 4, rock_bottom - 18, top_rx - 2, peak_y + 13,
                    rock_right - 3, rock_bottom - 5, false);

                // 碎裂棱线与细小矿物色纹：每块岩石的走向、亮度和颜色略有区别。
                draw_set_color(make_color_rgb(177 + (rock_i mod 3) * 8, 174 + (rock_i mod 2) * 9, 153 + (rock_i mod 4) * 5));
                draw_set_alpha(rock_a * 0.9);
                draw_line_width(top_lx + 4, peak_y + 20, rock_x - 5, rock_bottom - 29, 3);
                draw_line_width(rock_x - 5, rock_bottom - 29, rock_x + 3, rock_bottom - 18, 2);
                draw_set_color(make_color_rgb(111, 101, 83));
                draw_line_width(rock_x + 8, peak_y + 26, rock_x + 17, peak_y + 43, 2);
                draw_line_width(rock_x + 17, peak_y + 43, rock_x + 10, peak_y + 58, 1.5);

                // 少量暖色矿脉嵌在石缝里，不再用一圈黄色透明光罩包裹。
                if (rock_p > 0.16 && rock_p < 0.86 && (rock_i mod 2 == 0))
                {
                    draw_set_alpha(rock_a * 0.62);
                    draw_set_color(make_color_rgb(193, 151, 91));
                    draw_line_width(rock_x - 10, peak_y + 39, rock_x - 3, peak_y + 51, 2);
                    draw_line_width(rock_x - 3, peak_y + 51, rock_x - 8, peak_y + 63, 1.5);
                }
            }

            // 两侧更靠前的护肩石块向内倾斜，形成真正包住身体的弧度。
            for (var wing_i = 0; wing_i < 2; wing_i++)
            {
                var wing_side = (wing_i == 0) ? -1 : 1;
                var wing_x = rock_cx + wing_side * (82 + sin(rock_p * 24 + wing_i) * 3);
                var wing_top = rock_ground - 158 * rock_rise;
                var wing_inner = wing_x - wing_side * 22;
                draw_set_alpha(rock_a);
                draw_set_color(make_color_rgb(73, 81, 81));
                draw_triangle(wing_x - 22, rock_ground, wing_inner, wing_top + 14,
                    wing_x + 18, wing_top, false);
                draw_triangle(wing_x - 22, rock_ground, wing_x + 18, wing_top,
                    wing_x + 31, rock_ground - 8, false);
                draw_set_color(make_color_rgb(126, 133, 125));
                draw_triangle(wing_x - 12, rock_ground - 9, wing_inner + 2, wing_top + 22,
                    wing_x + 7, rock_ground - 34, false);
                draw_set_color(make_color_rgb(176, 171, 148));
                draw_line_width(wing_inner + 2, wing_top + 23, wing_x + 4, rock_ground - 34, 3);
                draw_set_color(make_color_rgb(88, 94, 88));
                draw_line_width(wing_x + 8, wing_top + 31, wing_x + 17, wing_top + 48, 2);
            }

            // 升起时的碎石、尘土与落地冲击；碎屑沿地面散开而非围成发光圆环。
            if (rock_p < 0.52)
            {
                var dust_fade = 1 - clamp((rock_p - 0.2) / 0.32, 0, 1);
                for (var debris_i = 0; debris_i < 16; debris_i++)
                {
                    var debris_a = 188 + debris_i * 11;
                    var debris_dist = 24 + clamp(rock_p / 0.52, 0, 1) * (48 + (debris_i mod 4) * 9);
                    var debris_x = rock_cx + lengthdir_x(debris_dist, debris_a);
                    var debris_y = rock_ground - 4 + lengthdir_y(debris_dist * 0.2, debris_a);
                    var debris_size = 2 + (debris_i mod 3) * 1.4;
                    draw_set_alpha(rock_a * dust_fade * 0.85);
                    draw_set_color(make_color_rgb(119 + (debris_i mod 4) * 7, 111 + (debris_i mod 3) * 6, 94 + (debris_i mod 2) * 8));
                    draw_triangle(debris_x - debris_size, debris_y + debris_size,
                        debris_x + 1, debris_y - debris_size,
                        debris_x + debris_size + 2, debris_y + 1, false);
                }
            }

            // 护壁稳定后，只有石缝间偶尔透出微弱地脉光，不覆盖整圈黄色光罩。
            if (rock_p > 0.34 && rock_p < 0.88)
            {
                var seam_a = rock_a * (0.28 + 0.12 * sin(t * 19));
                draw_set_alpha(seam_a);
                draw_set_color(make_color_rgb(205, 174, 117));
                draw_line_width(rock_cx - 98, rock_ground - 25, rock_cx - 88, rock_ground - 47, 2);
                draw_line_width(rock_cx + 89, rock_ground - 39, rock_cx + 101, rock_ground - 17, 2);
            }
        }
        break;

        case "super_fireball":
        {
            // 卡牌本体沿着可见弧线汇入苏灵兮身前；全程使用真实卡牌贴图。
            var gather_x = fx.sx;
            var gather_y = fx.sy;
            var mfi = obj_hand_controller.merge_fire_info;
            var duration = max(1, fx.duration);
            var raw_timer = floor(t * duration);
            var timing = obj_hand_controller.merge_fire_timing;

            if (mfi != noone && variable_struct_exists(mfi, "active") && mfi.active)
            {
                var cards = [];
                var hand_cards = variable_struct_exists(mfi, "hand_cards") ? mfi.hand_cards : [];
                for (var hci = 0; hci < array_length(hand_cards); hci++)
                {
                    var hc = hand_cards[hci];
                    cards[array_length(cards)] = {
                        sx: hc.x, sy: hc.y, spr: hc.sprite, inst: hc.inst,
                        group: 0, order: hci
                    };
                }

                var deck_n = min(mfi.deck_count, 6);
                for (var di = 0; di < deck_n; di++)
                    cards[array_length(cards)] = {
                        sx: room_width * 0.115 + di * 13,
                        sy: room_height * 0.89 - di * 2,
                        spr: mfi.card_sprite, inst: mfi.text_template,
                        group: 1, order: di
                    };

                var discard_n = min(mfi.discard_count, 6);
                for (var dci = 0; dci < discard_n; dci++)
                    cards[array_length(cards)] = {
                        sx: room_width * 0.945 - dci * 13,
                        sy: room_height * 0.89 - dci * 2,
                        spr: mfi.card_sprite, inst: mfi.text_template,
                        group: 2, order: dci
                    };

                var visible_n = array_length(cards);
                for (var ci = 0; ci < visible_n; ci++)
                {
                    var cd = cards[ci];
                    var start_x = cd.sx;
                    var start_y = cd.sy;
                    var orbit_a = ci * (360 / max(1, visible_n)) - 90;
                    var orbit_x = gather_x + lengthdir_x(720, orbit_a);
                    var orbit_y = gather_y - 88 + lengthdir_y(310, orbit_a);

                    var px = start_x;
                    var py = start_y;
                    // 卡牌放大约2.5倍。卡牌长轴始终顺着当前运动方向，不再正着漂移或抖动。
                    var pscale = 1.05;
                    var prot = 0;

                    if (raw_timer < timing.orbit_start)
                    {
                        // 起飞后立即走向外上方的弧线，不先垂直升高；用贝塞尔曲线保持位置连续。
                        var phase_a = clamp(raw_timer / max(1, timing.orbit_start), 0, 1);
                        var ease_a = phase_a * phase_a * (3 - 2 * phase_a);
                        var control_x = lerp(start_x, orbit_x, 0.5);
                        var control_y = min(start_y, orbit_y) - 190;
                        px = sqr(1 - ease_a) * start_x
                            + 2 * (1 - ease_a) * ease_a * control_x
                            + sqr(ease_a) * orbit_x;
                        py = sqr(1 - ease_a) * start_y
                            + 2 * (1 - ease_a) * ease_a * control_y
                            + sqr(ease_a) * orbit_y;

                        var next_a = min(1, ease_a + 0.012);
                        var next_x = sqr(1 - next_a) * start_x
                            + 2 * (1 - next_a) * next_a * control_x
                            + sqr(next_a) * orbit_x;
                        var next_y = sqr(1 - next_a) * start_y
                            + 2 * (1 - next_a) * next_a * control_y
                            + sqr(next_a) * orbit_y;
                        prot = point_direction(px, py, next_x, next_y) + 90;
                    }
                    else if (raw_timer < timing.orbit_end)
                    {
                        // 环绕时卡牌沿椭圆切线倾斜，视觉上像被轨道带着旋转。
                        var orbit_t = (raw_timer - timing.orbit_start) / max(1, timing.orbit_end - timing.orbit_start);
                        var spin_a = orbit_a + orbit_t * 230;
                        var orbit_rx = 720 - orbit_t * 112;
                        var orbit_ry = 310 - orbit_t * 40;
                        px = gather_x + lengthdir_x(orbit_rx, spin_a);
                        py = gather_y - 88 + lengthdir_y(orbit_ry, spin_a);
                        var next_spin = spin_a + 2;
                        var next_orbit_x = gather_x + lengthdir_x(orbit_rx, next_spin);
                        var next_orbit_y = gather_y - 88 + lengthdir_y(orbit_ry, next_spin);
                        prot = point_direction(px, py, next_orbit_x, next_orbit_y) + 90;
                    }
                    else if (raw_timer < timing.launch_frame)
                    {
                        // 最后收束：卡牌向火光聚点汇入，持续缩小。
                        var gather_t = clamp((raw_timer - timing.orbit_end) /
                            max(1, timing.launch_frame - timing.orbit_end), 0, 1);
                        var gather_ease = gather_t * gather_t * (3 - 2 * gather_t);
                        // 与环绕阶段的末帧严格衔接：起始角度、椭圆半径和中心位置连续，
                        // 避免卡牌绕完一圈后突然跳位造成明显卡顿感。
                        var final_a = orbit_a + 230 + gather_t * 300;
                        var gather_rx = 608 * (1 - gather_ease);
                        var gather_ry = 270 * (1 - gather_ease);
                        var gather_cy = gather_y - 88 + 88 * gather_ease;
                        px = gather_x + lengthdir_x(gather_rx, final_a);
                        py = gather_cy + lengthdir_y(gather_ry, final_a);
                        pscale = lerp(1.05, 0.035, gather_ease);

                        // 用收束轨迹的下一采样点计算朝向，让切线方向也与上一阶段连续。
                        var next_gather_t = min(1, gather_t + 0.012);
                        var next_gather_ease = next_gather_t * next_gather_t * (3 - 2 * next_gather_t);
                        var next_gather_a = orbit_a + 230 + next_gather_t * 300;
                        var next_gather_rx = 608 * (1 - next_gather_ease);
                        var next_gather_ry = 270 * (1 - next_gather_ease);
                        var next_gather_cy = gather_y - 88 + 88 * next_gather_ease;
                        var next_gather_x = gather_x + lengthdir_x(next_gather_rx, next_gather_a);
                        var next_gather_y = next_gather_cy + lengthdir_y(next_gather_ry, next_gather_a);
                        prot = point_direction(px, py, next_gather_x, next_gather_y) + 90;
                    }
                    else
                    {
                        // 卡牌已完全进入火光，不再绘制。
                        continue;
                    }

                    var card_alpha = (raw_timer >= timing.launch_frame - 5)
                        ? clamp((timing.launch_frame - raw_timer) / 5, 0, 1) : 1;
                    if (sprite_exists(cd.spr))
                    {
                        draw_sprite_ext(cd.spr, 0, px, py, pscale, pscale, prot,
                            c_white, card_alpha);
                        if (instance_exists(cd.inst) && pscale > 0.15)
                            card_draw_text(cd.inst, cd.spr, px, py, pscale, pscale, prot);
                    }
                }
            }

            // 聚点火焰：卡牌进入火光后才消失，随后火焰膨胀并发射。
            gpu_set_blendmode(1);
            var gather_end_t = timing.launch_frame / duration;
            if (t < gather_end_t)
            {
                var gather_p = clamp(t / max(0.001, gather_end_t), 0, 1);
                var core_grow = 18 + gather_p * 72 + sin(t * 24) * 9;
                draw_set_alpha(alpha * 0.32 * gather_p);
                draw_set_color(make_color_rgb(255, 55, 12));
                draw_circle(gather_x, gather_y, core_grow + 42, false);
                draw_set_alpha(alpha * 0.65 * gather_p);
                draw_set_color(make_color_rgb(255, 105, 20));
                draw_circle(gather_x, gather_y, core_grow, false);
                draw_set_alpha(alpha * gather_p);
                draw_set_color(make_color_rgb(255, 205, 75));
                draw_circle(gather_x, gather_y, core_grow * 0.58, false);
                draw_set_color(c_white);
                draw_circle(gather_x - 8, gather_y - 8, core_grow * 0.25, false);
            }
            else
            {
                var hit_t = max(timing.hit_ratio, timing.hit_min_frame / duration);
                var super_p = clamp((t - gather_end_t) / max(0.001, hit_t - gather_end_t), 0, 1);
                var super_x = lerp(fx.sx, fx.tx, super_p);
                var super_y = lerp(fx.sy, fx.ty, super_p);
                draw_set_alpha(alpha * 0.48);
                draw_set_color(make_color_rgb(255, 55, 10));
                draw_circle(super_x, super_y, 68, false);
                draw_set_alpha(alpha);
                draw_set_color(make_color_rgb(255, 105, 20));
                draw_circle(super_x, super_y, 48, false);
                draw_set_color(make_color_rgb(255, 195, 65));
                draw_circle(super_x, super_y, 31, false);
                draw_set_color(c_white);
                draw_circle(super_x - 9, super_y - 9, 13, false);
            }

            if (t > max(timing.hit_ratio, timing.hit_min_frame / duration))
            {
                var super_hit = clamp((t - max(timing.hit_ratio, timing.hit_min_frame / duration)) / 0.1, 0, 1);
                draw_set_color(make_color_rgb(255, 95, 15));
                draw_circle(fx.tx, fx.ty, 55 + super_hit * 140, true);
                for (var super_ray = 0; super_ray < 12; super_ray++)
                {
                    var super_a = super_ray * 30;
                    draw_line_width(fx.tx + lengthdir_x(18, super_a), fx.ty + lengthdir_y(18, super_a),
                        fx.tx + lengthdir_x(50 + super_hit * 115, super_a), fx.ty + lengthdir_y(50 + super_hit * 115, super_a), 11);
                }
            }
            gpu_set_blendmode(0);
        }
        break;

        case "cover_casting":
        {
            // 掩护施法：攻击部分是被压缩的奥术矢，连携部分则展开成有厚度的守护壁。
            var cover_dir = point_direction(fx.sx, fx.sy, fx.tx, fx.ty);
            var cover_perp = cover_dir + 90;
            var cover_x = lerp(fx.sx, fx.tx, travel_ease);
            var cover_y = lerp(fx.sy, fx.ty, travel_ease);
            var cover_flight = clamp(t / 0.62, 0, 1);
            var cover_hit = clamp((t - 0.52) / 0.34, 0, 1);
            var cover_hit_ease = cover_hit * cover_hit * (3 - 2 * cover_hit);

            // 飞行轨迹：两股错位的弧形魔力束夹着一条白色核心，不是圆球光弹。
            for (var cover_ribbon = 0; cover_ribbon < 2; cover_ribbon++)
            {
                var ribbon_side = (cover_ribbon == 0) ? -1 : 1;
                for (var cover_seg = 0; cover_seg < 9; cover_seg++)
                {
                    var ca = cover_seg / 9;
                    var cb = (cover_seg + 1) / 9;
                    var wave_a = ribbon_side * (10 + sin(ca * 12 + t * 18) * 5) * (1 - ca * 0.35);
                    var wave_b = ribbon_side * (10 + sin(cb * 12 + t * 18) * 5) * (1 - cb * 0.35);
                    var cax = lerp(fx.sx, cover_x, ca) + lengthdir_x(wave_a, cover_perp);
                    var cay = lerp(fx.sy, cover_y, ca) + lengthdir_y(wave_a, cover_perp);
                    var cbx = lerp(fx.sx, cover_x, cb) + lengthdir_x(wave_b, cover_perp);
                    var cby = lerp(fx.sy, cover_y, cb) + lengthdir_y(wave_b, cover_perp);
                    draw_set_alpha(alpha * (0.22 + 0.5 * (1 - ca)));
                    draw_set_color(cover_ribbon == 0
                        ? make_color_rgb(55, 145, 255) : make_color_rgb(105, 220, 255));
                    draw_line_width(cax, cay, cbx, cby, 8 * (1 - ca * 0.45));
                    draw_set_alpha(alpha * (0.72 - ca * 0.35));
                    draw_set_color(make_color_rgb(225, 250, 255));
                    draw_line_width(cax, cay, cbx, cby, 1.6);
                }
            }

            // 矢首由菱形晶核和两片侧翼组成，沿飞行方向切开空气。
            var cover_tip_x = cover_x + lengthdir_x(24, cover_dir);
            var cover_tip_y = cover_y + lengthdir_y(24, cover_dir);
            var cover_wing1_x = cover_x + lengthdir_x(13, cover_perp);
            var cover_wing1_y = cover_y + lengthdir_y(13, cover_perp);
            var cover_wing2_x = cover_x + lengthdir_x(13, cover_perp + 180);
            var cover_wing2_y = cover_y + lengthdir_y(13, cover_perp + 180);
            var cover_tail_x = cover_x - lengthdir_x(17, cover_dir);
            var cover_tail_y = cover_y - lengthdir_y(17, cover_dir);
            draw_set_alpha(alpha);
            draw_set_color(make_color_rgb(65, 160, 255));
            draw_triangle(cover_wing1_x, cover_wing1_y, cover_tip_x, cover_tip_y,
                cover_tail_x, cover_tail_y, false);
            draw_triangle(cover_tail_x, cover_tail_y, cover_tip_x, cover_tip_y,
                cover_wing2_x, cover_wing2_y, false);
            draw_set_color(make_color_rgb(235, 252, 255));
            draw_line_width(cover_tail_x, cover_tail_y, cover_tip_x, cover_tip_y, 3);
            draw_circle(cover_x, cover_y, 4.5, false);

            // 命中：四枚不等长的奥术楔片向外翻开，中心留下交错符纹。
            if (t > 0.52)
            {
                var impact_r = 18 + cover_hit_ease * 46;
                draw_set_alpha(alpha * (1 - cover_hit * 0.45));
                for (var impact_blade = 0; impact_blade < 4; impact_blade++)
                {
                    var ia = cover_dir + impact_blade * 90 + 45;
                    var il = impact_r * (0.72 + (impact_blade mod 3) * 0.14);
                    var ibx = fx.tx + lengthdir_x(9, ia + 90);
                    var iby = fx.ty + lengthdir_y(9, ia + 90);
                    var icx = fx.tx + lengthdir_x(il, ia);
                    var icy = fx.ty + lengthdir_y(il, ia);
                    var idx = fx.tx + lengthdir_x(9, ia - 90);
                    var idy = fx.ty + lengthdir_y(9, ia - 90);
                    draw_set_color(make_color_rgb(65, 155, 255));
                    draw_triangle(ibx, iby, icx, icy, idx, idy, false);
                    draw_set_color(make_color_rgb(220, 248, 255));
                    draw_line_width(fx.tx, fx.ty, icx, icy, 2);
                }
                draw_set_alpha(alpha * (1 - cover_hit * 0.55));
                draw_set_color(make_color_rgb(150, 220, 255));
                draw_circle(fx.tx, fx.ty, 20 + cover_hit_ease * 22, false);
                draw_set_color(make_color_rgb(235, 250, 255));
                draw_circle(fx.tx, fx.ty, 8 + cover_hit_ease * 5, false);
            }

            if (fx.complex)
            {
                var ally_x_now = instance_exists(fx.ally) ? fx.ally.x : fx.ally_x;
                var ally_y_now = instance_exists(fx.ally) ? fx.ally.y : fx.ally_y;

                // 掩护的含义是挡在连携角色与威胁之间，而不是把魔力输送给对方。
                // 护壁朝向敌人，先形成一道宽阔的弧面，再以晶片结构加固。
                var guard_dir = point_direction(ally_x_now, ally_y_now, fx.tx, fx.ty);
                var guard_perp = guard_dir + 90;
                var guard_p = clamp((t - 0.12) / 0.42, 0, 1);
                var guard_open = guard_p * guard_p * (3 - 2 * guard_p);
                var guard_fade = 1 - max(0, t - 0.82) / 0.18;
                var guard_depth = 42 * guard_open;
                var guard_half_w = 76 * guard_open;
                var guard_half_h = 96 * guard_open;

                var guard_cx = ally_x_now + lengthdir_x(guard_depth, guard_dir);
                var guard_cy = ally_y_now + lengthdir_y(guard_depth, guard_dir);
                var guard_lx = guard_cx + lengthdir_x(guard_half_w, guard_perp);
                var guard_ly = guard_cy + lengthdir_y(guard_half_w, guard_perp);
                var guard_rx = guard_cx - lengthdir_x(guard_half_w, guard_perp);
                var guard_ry = guard_cy - lengthdir_y(guard_half_w, guard_perp);
                var guard_top_x = guard_cx + lengthdir_x(guard_half_h, guard_dir - 90);
                var guard_top_y = guard_cy + lengthdir_y(guard_half_h, guard_dir - 90);
                var guard_bottom_x = guard_cx + lengthdir_x(guard_half_h * 0.78, guard_dir + 90);
                var guard_bottom_y = guard_cy + lengthdir_y(guard_half_h * 0.78, guard_dir + 90);

                if (guard_p > 0)
                {
                    // 主护面：三块略有弧度的晶片叠成一整面屏障，视觉重心朝向敌方。
                    draw_set_alpha(alpha * guard_fade * 0.19);
                    draw_set_color(make_color_rgb(55, 145, 245));
                    draw_triangle(guard_top_x, guard_top_y, guard_lx, guard_ly,
                        guard_bottom_x, guard_bottom_y, false);
                    draw_triangle(guard_top_x, guard_top_y, guard_bottom_x, guard_bottom_y,
                        guard_rx, guard_ry, false);

                    var guard_left_mid_x = lerp(guard_top_x, guard_lx, 0.56);
                    var guard_left_mid_y = lerp(guard_top_y, guard_ly, 0.56);
                    var guard_right_mid_x = lerp(guard_top_x, guard_rx, 0.56);
                    var guard_right_mid_y = lerp(guard_top_y, guard_ry, 0.56);
                    draw_set_alpha(alpha * guard_fade * 0.14);
                    draw_set_color(make_color_rgb(125, 210, 255));
                    draw_triangle(guard_top_x, guard_top_y, guard_left_mid_x, guard_left_mid_y,
                        guard_cx, guard_cy, false);
                    draw_triangle(guard_top_x, guard_top_y, guard_cx, guard_cy,
                        guard_right_mid_x, guard_right_mid_y, false);

                    // 厚实的外缘和内侧承力脊，表现屏障正在承受来自敌方的压力。
                    draw_set_alpha(alpha * guard_fade * 0.95);
                    draw_set_color(make_color_rgb(105, 195, 255));
                    draw_line_width(guard_top_x, guard_top_y, guard_lx, guard_ly, 5);
                    draw_line_width(guard_lx, guard_ly, guard_bottom_x, guard_bottom_y, 5);
                    draw_line_width(guard_bottom_x, guard_bottom_y, guard_rx, guard_ry, 5);
                    draw_line_width(guard_rx, guard_ry, guard_top_x, guard_top_y, 5);
                    draw_set_color(make_color_rgb(225, 250, 255));
                    draw_line_width(guard_top_x, guard_top_y, guard_cx, guard_cy, 2.2);
                    draw_line_width(guard_cx, guard_cy, guard_bottom_x, guard_bottom_y, 2.2);

                    // 横向晶脊把护面分成上、中、下三层，细节集中在屏障本身。
                    for (var guard_rib = 0; guard_rib < 3; guard_rib++)
                    {
                        var rib_t = 0.28 + guard_rib * 0.23;
                        var rib_y1 = lerp(guard_top_y, guard_bottom_y, rib_t);
                        var rib_x1 = lerp(guard_top_x, guard_bottom_x, rib_t);
                        var rib_span = guard_half_w * (0.72 + 0.12 * sin(rib_t * 180));
                        var rib_lx = rib_x1 + lengthdir_x(rib_span, guard_perp);
                        var rib_ly = rib_y1 + lengthdir_y(rib_span, guard_perp);
                        var rib_rx = rib_x1 - lengthdir_x(rib_span, guard_perp);
                        var rib_ry = rib_y1 - lengthdir_y(rib_span, guard_perp);
                        draw_set_alpha(alpha * guard_fade * (0.62 - guard_rib * 0.08));
                        draw_set_color(make_color_rgb(190, 235, 255));
                        draw_line_width(rib_lx, rib_ly, rib_rx, rib_ry, 1.6);
                    }

                    // 三枚大型楔形符片嵌在护壁上，像加固铆片而不是漂浮粒子。
                    for (var guard_plate = 0; guard_plate < 3; guard_plate++)
                    {
                        var plate_t = 0.22 + guard_plate * 0.27;
                        var plate_x = lerp(guard_top_x, guard_bottom_x, plate_t);
                        var plate_y = lerp(guard_top_y, guard_bottom_y, plate_t);
                        var plate_w = 8 + 3 * guard_open;
                        var plate_tip_x = plate_x + lengthdir_x(plate_w, guard_dir);
                        var plate_tip_y = plate_y + lengthdir_y(plate_w, guard_dir);
                        var plate_lx = plate_x + lengthdir_x(plate_w * 0.8, guard_perp);
                        var plate_ly = plate_y + lengthdir_y(plate_w * 0.8, guard_perp);
                        var plate_rx = plate_x - lengthdir_x(plate_w * 0.8, guard_perp);
                        var plate_ry = plate_y - lengthdir_y(plate_w * 0.8, guard_perp);
                        draw_set_alpha(alpha * guard_fade * 0.88);
                        draw_set_color(make_color_rgb(220, 248, 255));
                        draw_triangle(plate_tip_x, plate_tip_y, plate_lx, plate_ly,
                            plate_rx, plate_ry, false);
                    }

                    // 晶面内部再切出不规则的次级面：同一块护壁有不同折射方向。
                    var facet_upper_x = lerp(guard_top_x, guard_cx, 0.48);
                    var facet_upper_y = lerp(guard_top_y, guard_cy, 0.48);
                    var facet_lower_x = lerp(guard_cx, guard_bottom_x, 0.52);
                    var facet_lower_y = lerp(guard_cy, guard_bottom_y, 0.52);
                    var facet_left_x = lerp(guard_lx, guard_cx, 0.46);
                    var facet_left_y = lerp(guard_ly, guard_cy, 0.46);
                    var facet_right_x = lerp(guard_rx, guard_cx, 0.46);
                    var facet_right_y = lerp(guard_ry, guard_cy, 0.46);
                    draw_set_alpha(alpha * guard_fade * 0.48);
                    draw_set_color(make_color_rgb(175, 225, 255));
                    draw_line_width(guard_top_x, guard_top_y, facet_left_x, facet_left_y, 1.2);
                    draw_line_width(facet_left_x, facet_left_y, facet_upper_x, facet_upper_y, 1.2);
                    draw_line_width(guard_top_x, guard_top_y, facet_right_x, facet_right_y, 1.2);
                    draw_line_width(facet_right_x, facet_right_y, facet_upper_x, facet_upper_y, 1.2);
                    draw_line_width(facet_left_x, facet_left_y, facet_lower_x, facet_lower_y, 1.2);
                    draw_line_width(facet_right_x, facet_right_y, facet_lower_x, facet_lower_y, 1.2);
                    draw_line_width(facet_lower_x, facet_lower_y, guard_bottom_x, guard_bottom_y, 1.2);

                    // 晶面内的斜向刻痕不做规则网格，模拟天然冰晶的断面与层理。
                    for (var guard_etch = 0; guard_etch < 5; guard_etch++)
                    {
                        var etch_t = 0.16 + guard_etch * 0.16;
                        var etch_y = lerp(guard_top_y, guard_bottom_y, etch_t);
                        var etch_x = lerp(guard_top_x, guard_bottom_x, etch_t);
                        var etch_span = guard_half_w * (0.24 + (guard_etch mod 3) * 0.08);
                        var etch_side = (guard_etch mod 2 == 0) ? 1 : -1;
                        var etch_ax = etch_x + lengthdir_x(etch_span, guard_perp);
                        var etch_ay = etch_y + lengthdir_y(etch_span, guard_perp);
                        var etch_bx = etch_x + lengthdir_x(etch_span * 0.62, guard_perp + etch_side * 22);
                        var etch_by = etch_y + lengthdir_y(etch_span * 0.62, guard_perp + etch_side * 22);
                        draw_set_alpha(alpha * guard_fade * 0.34);
                        draw_set_color(make_color_rgb(210, 242, 255));
                        draw_line_width(etch_ax, etch_ay, etch_bx, etch_by, 1);
                    }

                    // 四个边角嵌入小型锁定节点，像护壁的结构扣件。
                    for (var guard_lock = 0; guard_lock < 4; guard_lock++)
                    {
                        var lock_x, lock_y;
                        if (guard_lock == 0)
                        {
                            lock_x = lerp(guard_top_x, guard_lx, 0.18);
                            lock_y = lerp(guard_top_y, guard_ly, 0.18);
                        }
                        else if (guard_lock == 1)
                        {
                            lock_x = lerp(guard_top_x, guard_rx, 0.18);
                            lock_y = lerp(guard_top_y, guard_ry, 0.18);
                        }
                        else if (guard_lock == 2)
                        {
                            lock_x = lerp(guard_lx, guard_bottom_x, 0.72);
                            lock_y = lerp(guard_ly, guard_bottom_y, 0.72);
                        }
                        else
                        {
                            lock_x = lerp(guard_rx, guard_bottom_x, 0.72);
                            lock_y = lerp(guard_ry, guard_bottom_y, 0.72);
                        }
                        draw_set_alpha(alpha * guard_fade * 0.82);
                        draw_set_color(make_color_rgb(225, 250, 255));
                        draw_circle(lock_x, lock_y, 3.2 * guard_open, false);
                        draw_set_color(make_color_rgb(100, 190, 255));
                        draw_line_width(lock_x - 5 * guard_open, lock_y,
                            lock_x + 5 * guard_open, lock_y, 1.1);
                        draw_line_width(lock_x, lock_y - 5 * guard_open,
                            lock_x, lock_y + 5 * guard_open, 1.1);
                    }

                    // 护壁表面有两道不闭合的弧形折射纹，沿边缘绕行但不形成光环。
                    for (var guard_arc = 0; guard_arc < 2; guard_arc++)
                    {
                        var arc_start = guard_dir - 78 + guard_arc * 22;
                        var arc_prev_x = guard_top_x;
                        var arc_prev_y = guard_top_y;
                        for (var guard_arc_seg = 1; guard_arc_seg <= 7; guard_arc_seg++)
                        {
                            var arc_t = guard_arc_seg / 8;
                            var arc_angle = arc_start + arc_t * 156;
                            var arc_radius = guard_half_w * (0.72 + guard_arc * 0.12);
                            var arc_x = guard_cx + lengthdir_x(arc_radius, arc_angle);
                            var arc_y = guard_cy + lengthdir_y(arc_radius * 0.52, arc_angle);
                            draw_set_alpha(alpha * guard_fade * 0.32);
                            draw_set_color(guard_arc == 0
                                ? make_color_rgb(205, 240, 255) : make_color_rgb(95, 180, 255));
                            draw_line_width(arc_prev_x, arc_prev_y, arc_x, arc_y, 1.1);
                            arc_prev_x = arc_x;
                            arc_prev_y = arc_y;
                        }
                    }

                    // 盾面中央刻有一枚分层的守护印记，核心固定在屏障上而非角色身上。
                    var seal_y = guard_cy - 5 * guard_open;
                    var seal_w = 15 * guard_open;
                    var seal_h = 23 * guard_open;
                    draw_set_alpha(alpha * guard_fade * 0.88);
                    draw_set_color(make_color_rgb(225, 250, 255));
                    draw_line_width(guard_cx, seal_y - seal_h, guard_cx + seal_w, seal_y,
                        1.8);
                    draw_line_width(guard_cx + seal_w, seal_y, guard_cx, seal_y + seal_h,
                        1.8);
                    draw_line_width(guard_cx, seal_y + seal_h, guard_cx - seal_w, seal_y,
                        1.8);
                    draw_line_width(guard_cx - seal_w, seal_y, guard_cx, seal_y - seal_h,
                        1.8);
                    draw_set_color(make_color_rgb(115, 205, 255));
                    draw_line_width(guard_cx, seal_y - seal_h * 0.58,
                        guard_cx, seal_y + seal_h * 0.58, 1.3);
                    draw_line_width(guard_cx - seal_w * 0.62, seal_y,
                        guard_cx + seal_w * 0.62, seal_y, 1.3);

                    // 受击方向的压力纹：短裂光向两侧散开，强化“挡住了”的感觉。
                    var pressure_x = guard_cx + lengthdir_x(guard_half_w * 0.5, guard_dir);
                    var pressure_y = guard_cy + lengthdir_y(guard_half_w * 0.5, guard_dir);
                    for (var guard_stress = 0; guard_stress < 4; guard_stress++)
                    {
                        var stress_a = guard_perp + (guard_stress - 1.5) * 19;
                        var stress_len = (12 + (guard_stress mod 2) * 8) * guard_open;
                        draw_set_alpha(alpha * guard_fade * 0.68);
                        draw_set_color(make_color_rgb(205, 240, 255));
                        draw_line_width(pressure_x, pressure_y,
                            pressure_x + lengthdir_x(stress_len, stress_a),
                            pressure_y + lengthdir_y(stress_len, stress_a), 1.6);
                    }
                }
            }
        }
        break;
    }
}

// ============================================================
// 苏灵兮初始牌三合一：共鸣、汇聚、融合光爆的独立视觉层。
// ============================================================
for (var merge_draw_i = 0; merge_draw_i < array_length(merge_sequences); merge_draw_i++)
{
    var draw_seq = merge_sequences[merge_draw_i];
    var merge_p = clamp((current_time - draw_seq.start_time) / max(1, draw_seq.duration), 0, 1);
    var merge_alpha = 1;

    if (merge_p < 0.25)
    {
        // 第一阶段：三枚共鸣光环分别围绕三张牌，细线连接彼此。
        var resonance_p = merge_p / 0.25;
        for (var resonance_i = 0; resonance_i < array_length(draw_seq.cards); resonance_i++)
        {
            var resonance_card = draw_seq.cards[resonance_i].card;
            if (!instance_exists(resonance_card)) continue;
            var resonance_r = 34 + sin(resonance_p * pi * 2 + resonance_i * 2) * 5;
            draw_set_alpha(0.72);
            draw_set_color(make_color_rgb(135, 205, 255));
            draw_circle(resonance_card.x, resonance_card.y, resonance_r, true);
            draw_set_alpha(0.8);
            draw_set_color(make_color_rgb(220, 240, 255));
            draw_circle(resonance_card.x, resonance_card.y, 4 + sin(resonance_p * pi * 4) * 1.5, false);
        }
        draw_set_alpha(0.45);
        draw_set_color(make_color_rgb(160, 215, 255));
        for (var resonance_link = 0; resonance_link < 3; resonance_link++)
        {
            var link_a = draw_seq.cards[resonance_link].card;
            var link_b = draw_seq.cards[(resonance_link + 1) mod 3].card;
            if (instance_exists(link_a) && instance_exists(link_b))
                draw_line_width(link_a.x, link_a.y, link_b.x, link_b.y, 2);
        }
    }
    else if (merge_p < 0.78)
    {
        // 第二阶段：能量丝线被牵引至中心，中心符环逐渐收紧。
        var gather_p = (merge_p - 0.25) / 0.53;
        var gather_ease = 1 - power(1 - gather_p, 2);
        var gather_r = lerp(72, 22, gather_ease);
        draw_set_alpha(0.55 * (1 - gather_ease * 0.35));
        draw_set_color(make_color_rgb(100, 185, 255));
        draw_circle(draw_seq.center_x, draw_seq.center_y, gather_r, true);
        draw_set_alpha(0.85);
        draw_set_color(make_color_rgb(195, 230, 255));
        draw_circle(draw_seq.center_x, draw_seq.center_y, gather_r * 0.52, true);

        for (var gather_i = 0; gather_i < array_length(draw_seq.cards); gather_i++)
        {
            var gather_card = draw_seq.cards[gather_i].card;
            if (!instance_exists(gather_card)) continue;
            draw_set_alpha(0.75);
            draw_set_color(make_color_rgb(145, 210, 255));
            draw_line_width(gather_card.x, gather_card.y, draw_seq.center_x, draw_seq.center_y, 3);
            for (var gather_dot = 0; gather_dot < 3; gather_dot++)
            {
                var dot_t = frac(gather_p * 1.7 + gather_dot * 0.31 + gather_i * 0.17);
                var dot_x = lerp(gather_card.x, draw_seq.center_x, dot_t);
                var dot_y = lerp(gather_card.y, draw_seq.center_y, dot_t);
                draw_set_alpha(0.9);
                draw_set_color(c_white);
                draw_circle(dot_x, dot_y, 2.5 + (1 - dot_t) * 2, false);
            }
        }
    }
    else
    {
        // 第三阶段：中心先凝成亮核，再迅速向外绽放成融合光爆。
        var burst_p = (merge_p - 0.78) / 0.22;
        var burst_radius = 18 + burst_p * 118;
        var burst_fade = 1 - burst_p;
        draw_set_alpha(0.24 * burst_fade);
        draw_set_color(make_color_rgb(115, 185, 255));
        draw_circle(draw_seq.center_x, draw_seq.center_y, burst_radius, false);
        draw_set_alpha(0.9 * burst_fade);
        draw_set_color(make_color_rgb(225, 245, 255));
        draw_circle(draw_seq.center_x, draw_seq.center_y, max(2, 20 * (1 - burst_p)), false);
        draw_set_alpha(0.85 * burst_fade);
        draw_set_color(make_color_rgb(175, 220, 255));
        for (var burst_ray = 0; burst_ray < 12; burst_ray++)
        {
            var burst_angle = burst_ray * 30 + burst_p * 15;
            var ray_inner = 12 + burst_p * 18;
            var ray_outer = 28 + burst_p * 105;
            draw_line_width(
                draw_seq.center_x + lengthdir_x(ray_inner, burst_angle),
                draw_seq.center_y + lengthdir_y(ray_inner, burst_angle),
                draw_seq.center_x + lengthdir_x(ray_outer, burst_angle),
                draw_seq.center_y + lengthdir_y(ray_outer, burst_angle),
                max(1, 4 * burst_fade)
            );
        }
    }
}
draw_set_alpha(1);
draw_set_color(c_white);


 // ============================================================
 // ============================================================
// ============================================================
// 状态牌常驻特效：手绘笔触版
// 用不规则、两端收锋的彩色笔触代替机械式圆环。
// ============================================================

// 绘制一条带有弯曲、粗细变化和高光边缘的手绘笔触。
// 多层叠画：柔光底色 -> 主色笔触 -> 偏移高光。
var _state_paint_stroke = function(_px, _py, _ang, _len, _bend, _width, _col, _alpha, _phase)
{
    // 用分段曲线线段绘制，避免三角形条带在不同图形后端上退化成灰色矩形。
    // 三层叠画：柔光、带粗细变化的主笔触、断续高光。
    var _steps = 16;
    var _last_x = _px + lengthdir_x(-_len * 0.5, _ang);
    var _last_y = _py + lengthdir_y(-_len * 0.5, _ang);

    // 柔光底层
    draw_set_color(_col);
    draw_set_alpha(_alpha * 0.16);
    for (var _s = 1; _s <= _steps; _s++)
    {
        var _u = _s / _steps;
        var _curve_ang = _ang + (_u - 0.5) * _bend + sin(_u * pi) * _phase;
        var _dist = (_u - 0.5) * _len;
        var _cx = _px + lengthdir_x(_dist, _curve_ang);
        var _cy = _py + lengthdir_y(_dist, _curve_ang);
        draw_line_width(_last_x, _last_y, _cx, _cy, _width * 3.2);
        _last_x = _cx;
        _last_y = _cy;
    }

    // 主色笔触：每段宽度随曲线变化，首尾自然收尖
    _last_x = _px + lengthdir_x(-_len * 0.5, _ang);
    _last_y = _py + lengthdir_y(-_len * 0.5, _ang);
    for (var _s = 1; _s <= _steps; _s++)
    {
        var _u = _s / _steps;
        var _curve_ang = _ang + (_u - 0.5) * _bend + sin(_u * pi) * _phase;
        var _dist = (_u - 0.5) * _len;
        var _cx = _px + lengthdir_x(_dist, _curve_ang);
        var _cy = _py + lengthdir_y(_dist, _curve_ang);
        var _taper = power(max(0, sin(_u * pi)), 0.72);
        var _w = _width * (0.12 + _taper * 0.88) * (0.86 + 0.14 * sin(_u * pi * 5 + _phase));
        draw_set_color(_col);
        draw_set_alpha(_alpha * (0.58 + 0.42 * _taper));
        draw_line_width(_last_x, _last_y, _cx, _cy, max(1, _w * 1.7));
        draw_circle(_cx, _cy, max(0.5, _w * 0.72), false);
        _last_x = _cx;
        _last_y = _cy;
    }

    // 细碎高光，只在笔触中段断续出现，避免形成整齐描边
    draw_set_color(c_white);
    for (var _s = 2; _s < _steps; _s += 3)
    {
        var _u = _s / _steps;
        var _curve_ang = _ang + (_u - 0.5) * _bend + sin(_u * pi) * _phase;
        var _dist = (_u - 0.5) * _len;
        var _cx = _px + lengthdir_x(_dist, _curve_ang) + lengthdir_x(_width * 0.2, _curve_ang + 90);
        var _cy = _py + lengthdir_y(_dist, _curve_ang) + lengthdir_y(_width * 0.2, _curve_ang + 90);
        var _taper = power(max(0, sin(_u * pi)), 0.8);
        draw_set_alpha(_alpha * 0.42 * _taper);
        draw_circle(_cx, _cy, max(0.5, _width * 0.18 * _taper), false);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
};

// 阅读：回合开始时先在角色身前浮现一本书，完成一次翻页后才打开发现界面。
if (reading_flip_active && instance_exists(reading_flip_owner))
{
    var flip_p = clamp(reading_flip_timer / 42, 0, 1);
    var flip_fade = min(1, flip_p * 5, (1 - flip_p) * 5);
    var flip_x = reading_flip_owner.x;
    var flip_y = reading_flip_owner.y - 58;
    var flip_scale = 1.0 + sin(flip_p * pi) * 0.16;
    var flip_half_w = 42 * flip_scale;
    var flip_half_h = 29 * flip_scale;
    var flip_fold = max(0.08, abs(cos(flip_p * pi)));
    var flip_right_x = flip_x + flip_half_w * flip_fold;

    draw_set_alpha(0.18 * flip_fade);
    draw_set_color(make_color_rgb(165, 130, 225));
    draw_ellipse(flip_x - flip_half_w - 8, flip_y - 24,
        flip_x + flip_half_w + 8, flip_y + 25, false);

    // 左页与正在翻动的右页，右页宽度随动画收拢再展开。
    draw_set_alpha(0.94 * flip_fade);
    draw_set_color(make_color_rgb(239, 229, 255));
    draw_triangle(flip_x - flip_half_w, flip_y - flip_half_h,
        flip_x, flip_y - flip_half_h + 5,
        flip_x, flip_y + flip_half_h, false);
    draw_triangle(flip_x - flip_half_w, flip_y - flip_half_h,
        flip_x, flip_y + flip_half_h,
        flip_x - flip_half_w + 4, flip_y + flip_half_h - 4, false);
    draw_triangle(flip_x, flip_y - flip_half_h + 5,
        flip_right_x, flip_y - flip_half_h,
        flip_right_x, flip_y + flip_half_h - 4, false);
    draw_triangle(flip_x, flip_y - flip_half_h + 5,
        flip_right_x, flip_y + flip_half_h - 4,
        flip_x, flip_y + flip_half_h, false);

    draw_set_alpha(0.95 * flip_fade);
    draw_set_color(make_color_rgb(174, 137, 225));
    draw_line_width(flip_x, flip_y - flip_half_h + 3, flip_x, flip_y + flip_half_h + 2, 2.4);
    draw_line_width(flip_x - flip_half_w, flip_y - flip_half_h,
        flip_x, flip_y - flip_half_h + 5, 1.8);
    draw_line_width(flip_x, flip_y - flip_half_h + 5,
        flip_right_x, flip_y - flip_half_h, 1.8);
    draw_line_width(flip_x - flip_half_w, flip_y - flip_half_h,
        flip_x - flip_half_w + 4, flip_y + flip_half_h - 4, 1.8);
    draw_line_width(flip_x, flip_y + flip_half_h,
        flip_right_x, flip_y + flip_half_h - 4, 1.8);

    draw_set_color(c_white);
    for (var flip_line = 0; flip_line < 3; flip_line++)
    {
        var flip_line_y = flip_y - 10 + flip_line * 9;
        draw_line_width(flip_x - 33, flip_line_y, flip_x - 9, flip_line_y + 1, 1.0);
        draw_line_width(flip_x + 8, flip_line_y + 1,
            flip_x + max(10, flip_half_w * flip_fold - 8), flip_line_y, 1.0);
    }

    // 翻页完成的一瞬间，书页边缘掠过一圈淡紫色纸光。
    if (flip_p > 0.28 && flip_p < 0.78)
    {
        draw_set_alpha((1 - abs(flip_p - 0.53) / 0.25) * 0.72);
        draw_set_color(make_color_rgb(224, 207, 255));
        draw_line_width(flip_x + 3, flip_y - flip_half_h - 5,
            flip_x + 8 + flip_half_w * flip_fold, flip_y - flip_half_h - 11, 2.0);
        draw_circle(flip_x + flip_half_w * flip_fold + 5, flip_y + 3, 2.0, false);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

for (var state_draw_i = 0; state_draw_i < array_length(state_card_vfx); state_draw_i++)
{
    var state_fx_draw = state_card_vfx[state_draw_i];
    if (!instance_exists(state_fx_draw.owner)) continue;
    if (discover_active) continue; // 发现界面的黑幕必须压住持续状态光效。

    var state_owner = state_fx_draw.owner;
    var state_x = state_owner.x;
    var state_y = state_owner.y + 18; // 持续状态以角色躯干为中心，不再压在裙摆/脚边。
    var state_t = state_fx_draw.timer * 0.4; // 所有持续状态整体放慢约 2.5 倍，避免高频颤动。
    var state_pulse = (state_fx_draw.pulse > 0)
        ? (state_fx_draw.pulse / 18) * state_fx_draw.pulse_strength : 0;
    var state_breathe = 0.5 + 0.5 * sin(state_t * 1.7);
    var state_sway = sin(state_t * 0.9) * 2.5;
    var state_color = make_color_rgb(120, 190, 255);
    var state_high = c_white;

    switch (state_fx_draw.card_id)
    {
        case 23: state_color = make_color_rgb(255, 112, 35); state_high = make_color_rgb(255, 232, 165); break;
        case 7:  state_color = make_color_rgb(90, 190, 215); state_high = make_color_rgb(220, 250, 255); break;
        case 37: state_color = make_color_rgb(155, 135, 245); state_high = make_color_rgb(235, 225, 255); break;
        case 43: state_color = make_color_rgb(190, 115, 250); state_high = make_color_rgb(250, 225, 255); break;
        case 44: state_color = make_color_rgb(95, 215, 185); state_high = make_color_rgb(220, 255, 245); break;
        case 52: state_color = make_color_rgb(240, 195, 95); state_high = make_color_rgb(255, 248, 210); break;
        case 57: state_color = make_color_rgb(255, 145, 180); state_high = make_color_rgb(255, 230, 240); break;
    }

    var state_strength = 0.68 + state_breathe * 0.12 + state_pulse * 0.45;
    var state_rot = state_t * 0.55;

    // 友谊的轨道围绕全身绘制，不再叠加脚边/裙摆位置的通用颜料拖痕。
    if (state_fx_draw.card_id != 57)
    {
        _state_paint_stroke(state_x - 22, state_y + 1, 8 + state_sway, 31, 24, 2.0, state_color, 0.25 * state_strength, 0.5);
        _state_paint_stroke(state_x + 18, state_y - 2, 174 - state_sway, 25, -27, 1.5, state_color, 0.22 * state_strength, -0.4);
    }

    switch (state_fx_draw.card_id)
    {
        case 23: // 星火与燎原：几笔向上撕开的火舌，围绕一枚跃动火种
        {
            var fire_y = state_y - 12 + sin(state_t * 2.4) * 2;
            draw_set_alpha(0.2 + state_pulse * 0.25);
            draw_set_color(state_color);
            draw_circle(state_x, fire_y, 13 + state_breathe * 3, false);
            _state_paint_stroke(state_x - 10, fire_y - 4, 258 + sin(state_t * 1.4) * 7, 28, 30, 4.8, state_color, state_strength, 0.7);
            _state_paint_stroke(state_x + 3, fire_y - 7, 276 + sin(state_t * 1.8) * 9, 36, -24, 5.4, state_color, state_strength, -0.5);
            _state_paint_stroke(state_x + 13, fire_y - 1, 292 + sin(state_t * 1.2) * 8, 24, 35, 3.5, state_color, state_strength * 0.85, 0.8);
            _state_paint_stroke(state_x - 2, fire_y - 10, 248, 17, -18, 2.0, state_high, 0.72, 0.2);
            draw_set_alpha(0.82);
            draw_set_color(state_high);
            draw_circle(state_x, fire_y, 2.5 + state_pulse * 2, false);
            // 飞散的火星使用大小不一的短笔点
            for (var fire_i = 0; fire_i < 5; fire_i++)
            {
                var fire_phase = state_t * 0.045 + fire_i * 0.19;
                var fire_x = state_x + lengthdir_x(18 + fire_i * 3, fire_i * 71 + 20);
                var fire_yy = fire_y - 8 - abs(sin(fire_phase * pi)) * (8 + fire_i * 2);
                draw_set_alpha(0.45 + 0.35 * sin(fire_phase * pi));
                draw_set_color((fire_i mod 2 == 0) ? state_high : state_color);
                draw_circle(fire_x, fire_yy, 1 + (fire_i mod 3) * 0.55, false);
            }
        }
        break;

        case 7: // 元素共鸣：四枚元素灵光在上半身周围分层漂浮、交替环绕
        {
            // 把持续光效抬到胸口与肩部附近，避免贴在裙摆/脚边。
            var elem_cx = state_x;
            var elem_cy = state_y - 62;
            var elem_scale = 2.0;
            var elem_cols = [make_color_rgb(255,145,85), make_color_rgb(105,205,255),
                             make_color_rgb(125,225,170), make_color_rgb(205,155,255)];
            var elem_highs = [make_color_rgb(255,225,175), make_color_rgb(225,248,255),
                              make_color_rgb(220,255,225), make_color_rgb(245,225,255)];

            // 四枚元素核心各自有速度和高度，不再是固定的四段裙边弧线。
            for (var elem_i = 0; elem_i < 4; elem_i++)
            {
                var elem_phase = state_t * (1.05 + elem_i * 0.075) + elem_i * 90;
                var elem_ang = elem_phase + sin(state_t * 0.7 + elem_i * 2.1) * 12;
                var elem_rx = (53 + sin(state_t * 0.36 + elem_i * 1.8) * 3) * elem_scale;
                var elem_ry = (34 + cos(state_t * 0.32 + elem_i * 1.4) * 3) * elem_scale;
                var elem_x = elem_cx + lengthdir_x(elem_rx, elem_ang);
                var elem_y = elem_cy + lengthdir_y(elem_ry, elem_ang)
                    + sin(state_t * 0.66 + elem_i * 2.3) * 20;
                var elem_col = elem_cols[elem_i];
                var elem_hi = elem_highs[elem_i];
                var elem_dir = elem_ang + 68 + sin(state_t * 1.3 + elem_i) * 16;
                var elem_len = (30 + (elem_i mod 3) * 9) * elem_scale;

                // 每种元素都有独立的外层柔光、主形体和亮色内纹。
                _state_paint_stroke(elem_x, elem_y, elem_dir - 8, elem_len + 10,
                    38 + elem_i * 7, 5.2, elem_col, 0.3, sin(state_t + elem_i) * 0.8);
                _state_paint_stroke(elem_x, elem_y, elem_dir, elem_len,
                    (elem_i mod 2 == 0) ? 24 : -28, 2.7, elem_col, 0.92, elem_i * 0.55);
                _state_paint_stroke(elem_x - 2, elem_y - 2, elem_dir + 9,
                    elem_len * 0.62, 8, 1.05, elem_hi, 0.88, -elem_i * 0.3);

                // 元素细节：火焰分叉、冰晶棱线、风羽短枝、岩片裂纹各不相同。
                if (elem_i == 0)
                {
                    _state_paint_stroke(elem_x + 5, elem_y - 5, elem_dir - 32,
                        32, 36, 2.2, elem_hi, 0.9, 0.4);
                    _state_paint_stroke(elem_x - 4, elem_y + 3, elem_dir + 42,
                        24, -28, 1.6, elem_col, 0.82, -0.5);
                }
                else if (elem_i == 1)
                {
                    _state_paint_stroke(elem_x + 3, elem_y - 4, elem_dir + 90,
                        34, 14, 1.8, elem_hi, 0.92, 0.2);
                    _state_paint_stroke(elem_x - 5, elem_y + 2, elem_dir - 55,
                        22, -16, 1.4, elem_col, 0.78, -0.4);
                }
                else if (elem_i == 2)
                {
                    for (var elem_b = 0; elem_b < 3; elem_b++)
                    {
                        var elem_bx = elem_x + lengthdir_x(7 + elem_b * 5, elem_dir);
                        var elem_by = elem_y + lengthdir_y(5 + elem_b * 3, elem_dir);
                        _state_paint_stroke(elem_bx, elem_by, elem_dir + 90 + elem_b * 13,
                            (10 + elem_b * 2) * elem_scale, 10, 1.3, elem_hi, 0.78, elem_b * 0.3);
                    }
                }
                else
                {
                    _state_paint_stroke(elem_x + 4, elem_y + 2, elem_dir + 118,
                        28, 24, 2.0, elem_hi, 0.86, 0.3);
                    _state_paint_stroke(elem_x - 3, elem_y - 3, elem_dir - 28,
                        20, -32, 1.5, elem_col, 0.8, -0.3);
                }

                // 明确的元素核心与两颗不等距碎光，让每枚灵光在画面中可辨认。
                draw_set_alpha(0.72 + 0.18 * sin(state_t * 2.1 + elem_i * 1.7));
                draw_set_color(elem_hi);
                draw_circle(elem_x, elem_y, 2.8 + (elem_i mod 2) * 0.8, false);
                draw_set_alpha(0.58);
                draw_set_color(elem_col);
                draw_circle(elem_x + lengthdir_x(18, elem_ang + 48),
                    elem_y + lengthdir_y(12, elem_ang + 48), 1.5, false);
            }

            // 四股颜色不同的细流在角色肩部上方交错穿行，运动方向与灵光不同步。
            for (var elem_flow = 0; elem_flow < 4; elem_flow++)
            {
                var elem_flow_a = state_t * (0.62 + elem_flow * 0.09) * (elem_flow mod 2 == 0 ? 1 : -1)
                    + elem_flow * 91;
                var elem_flow_x = elem_cx + lengthdir_x((25 + elem_flow * 4) * elem_scale, elem_flow_a);
                var elem_flow_y = elem_cy + lengthdir_y(34, elem_flow_a)
                    + sin(state_t * 0.48 + elem_flow * 2) * 16;
                _state_paint_stroke(elem_flow_x, elem_flow_y, elem_flow_a + 72,
                    (43 + (elem_flow mod 2) * 12) * elem_scale, 46, 1.8,
                    elem_cols[(elem_flow + 1) mod 4], 0.52, elem_flow * 0.4);
            }

            // 中央只留一枚小型交汇光核，不画大圆环。
            draw_set_alpha(0.18 + state_breathe * 0.12 + state_pulse * 0.18);
            draw_set_color(make_color_rgb(180,220,255));
            draw_circle(elem_cx, elem_cy, (12 + state_breathe * 3) * elem_scale, false);
            draw_set_alpha(0.72);
            draw_set_color(c_white);
            draw_circle(elem_cx, elem_cy, (2.0 + state_pulse) * elem_scale, false);
        }
        break;

        case 37: // 阅读：放大后的摊开书本稳定悬在脚边
        {
            var book_y = state_owner.y + 174;
            var book_w = 66;
            var book_h = 36;
            var page_breathe = sin(state_t * 0.45) * 2.0;
            var page_top = book_y - book_h * 0.5;
            var page_bottom = book_y + book_h * 0.5;

            // 书页先铺柔光，再用不完全对称的纸页轮廓明确表现出一本摊开的书。
            draw_set_alpha(0.16);
            draw_set_color(state_color);
            draw_ellipse(state_x - book_w - 8, book_y - 7,
                state_x + book_w + 8, book_y + 12, false);

            draw_set_alpha(0.92);
            draw_set_color(make_color_rgb(224, 213, 250));
            draw_triangle(state_x - book_w, page_top + 4,
                state_x, page_top + 8 + page_breathe,
                state_x, page_bottom, false);
            draw_triangle(state_x - book_w, page_top + 4,
                state_x, page_bottom,
                state_x - book_w + 5, page_bottom - 5, false);
            draw_triangle(state_x, page_top + 8 + page_breathe,
                state_x + book_w, page_top + 2,
                state_x + book_w - 4, page_bottom - 5, false);
            draw_triangle(state_x, page_top + 8 + page_breathe,
                state_x + book_w - 4, page_bottom - 5,
                state_x, page_bottom, false);

            // 纸页边缘、书脊与分层页芯。
            draw_set_alpha(0.95);
            draw_set_color(state_color);
            draw_line_width(state_x - book_w, page_top + 4, state_x - book_w + 5, page_bottom - 5, 2.4);
            draw_line_width(state_x - book_w + 5, page_bottom - 5, state_x, page_bottom, 2.0);
            draw_line_width(state_x, page_bottom, state_x + book_w - 4, page_bottom - 5, 2.0);
            draw_line_width(state_x + book_w - 4, page_bottom - 5, state_x + book_w, page_top + 2, 2.4);
            draw_line_width(state_x - book_w, page_top + 4, state_x, page_top + 8 + page_breathe, 2.0);
            draw_line_width(state_x, page_top + 8 + page_breathe, state_x + book_w, page_top + 2, 2.0);
            draw_line_width(state_x, page_top + 7, state_x, page_bottom + 1, 3.0);

            draw_set_color(state_high);
            for (var book_line = 0; book_line < 3; book_line++)
            {
                var line_y = book_y - 10 + book_line * 9;
                draw_line_width(state_x - 52, line_y, state_x - 13, line_y + 2, 1.15);
                draw_line_width(state_x + 13, line_y + 2, state_x + 51, line_y - 1, 1.15);
            }

            // 书页上方只有少量纸屑般的灵光，不再让书本本身显得过小。
            for (var book_i = 0; book_i < 4; book_i++)
            {
                var book_phase = (state_t * 0.018 + book_i * 0.23) mod 1;
                draw_set_alpha((1 - book_phase) * 0.58);
                draw_set_color(state_high);
                draw_circle(state_x + lengthdir_x(36 + book_i * 7, 235 + book_i * 31),
                    book_y - 13 - book_phase * 17, 1.2 + (book_i mod 2) * 0.7, false);
            }
        }
        break;

        case 43: // 女巫吟唱：虚空在我方空间各处短暂显现咒文，不出现法阵或环形轨道
        {
            var chant_cols = [make_color_rgb(132,91,198), make_color_rgb(183,145,225),
                make_color_rgb(112,166,218), make_color_rgb(231,215,250)];
            var chant_glow = make_color_rgb(235,221,255);

            // 咒文在我方半场的若干固定锚点轮流显现；每次停留数秒后淡出，再在别处续写。
            // 锚点以角色为参照，横向覆盖较宽范围，纵向分布于头顶至场地中部。
            var chant_offsets_x = [-205, -132, -48, 42, 128, 205, -166, 88];
            var chant_offsets_y = [-118, -226, -162, -268, -112, -208, -54, -304];
            for (var chant_i = 0; chant_i < 8; chant_i++)
            {
                var chant_phase = (state_t * 0.008 + chant_i * 0.371) mod 1;
                if (chant_phase > 0.72) continue;
                var chant_fade = (chant_phase < 0.52) ? 1 : (1 - (chant_phase - 0.52) / 0.20);
                var chant_x = state_x + chant_offsets_x[chant_i];
                var chant_y = state_owner.y + chant_offsets_y[chant_i];
                var chant_size = 12 + (chant_i mod 3) * 2.5;
                var chant_col = chant_cols[chant_i mod 3];

                // 不画圆环或法阵，只让少量细腻的咒文笔画短暂悬浮在空间中。
                draw_set_alpha(0.18 * chant_fade);
                draw_set_color(chant_col);
                draw_circle(chant_x, chant_y, chant_size * 2.2, false);

                draw_set_alpha(0.82 * chant_fade);
                draw_set_color(chant_glow);
                draw_line_width(chant_x - chant_size, chant_y + chant_size * 0.25,
                    chant_x - 1, chant_y - chant_size, 2.4);
                draw_line_width(chant_x - 1, chant_y - chant_size,
                    chant_x + chant_size, chant_y + chant_size * 0.15, 2.4);
                draw_line_width(chant_x - chant_size * 0.55, chant_y + chant_size * 0.35,
                    chant_x + chant_size * 0.5, chant_y + chant_size * 0.35, 1.8);
                draw_line_width(chant_x + chant_size * 0.1, chant_y - chant_size * 0.5,
                    chant_x + chant_size * 0.1, chant_y + chant_size, 1.6);

                draw_set_alpha(0.72 * chant_fade);
                draw_set_color(chant_col);
                draw_circle(chant_x - chant_size * 1.35, chant_y + chant_size * 0.65, 1.6, false);
                draw_circle(chant_x + chant_size * 1.35, chant_y - chant_size * 0.75, 1.3, false);
            }
        }
        break;

        case 57: // 友谊由角色 Draw 事件分前后层绘制，保证衣服遮挡关系。
            break;

        case 44: // 风息庭：持续盘旋的羽片风庭；回合触发时由 state_pulse 加强。
        {
            var wind_y = state_y - 12 + sin(state_t * 1.1) * 2;
            var wind_pulse = state_pulse;
            var wind_cols = [make_color_rgb(65, 160, 195), make_color_rgb(100, 215, 220),
                make_color_rgb(175, 235, 230), make_color_rgb(225, 250, 245)];

            // 两道不闭合、错位流动的风纱，始终轻微摆动。
            for (var wind_stream = 0; wind_stream < 4; wind_stream++)
            {
                var wind_ang = 330 + wind_stream * 79 + sin(state_t * (0.7 + wind_stream * 0.08)) * 13;
                var wind_len = 42 + (wind_stream mod 3) * 13 + wind_pulse * 12;
                var wind_x = state_x + lengthdir_x(9 + wind_stream * 5, wind_ang);
                var wind_yy = wind_y + lengthdir_y(5, wind_ang);
                _state_paint_stroke(wind_x, wind_yy, wind_ang, wind_len, 24 - wind_stream * 9,
                    1.1 + (wind_stream mod 2) * 0.65, wind_cols[wind_stream mod 4],
                    0.42 + wind_pulse * 0.22, sin(state_t + wind_stream) * 0.7);
            }

            // 五片持续绕身缓慢漂移的羽片，每片带有羽轴和细羽枝。
            for (var feather_i = 0; feather_i < 5; feather_i++)
            {
                var feather_ang = 195 + feather_i * 39 + sin(state_t * (0.62 + feather_i * 0.04) + feather_i) * 11;
                var feather_x = state_x + lengthdir_x(17 + (feather_i mod 3) * 6, feather_ang);
                var feather_yy = wind_y + lengthdir_y(8 + (feather_i mod 2) * 3, feather_ang);
                var feather_len = 29 + (feather_i mod 3) * 7 + wind_pulse * 5;
                var feather_col = wind_cols[feather_i mod 4];

                _state_paint_stroke(feather_x, feather_yy, feather_ang - 90, feather_len, 25,
                    4.2, feather_col, 0.86, 0.6);
                _state_paint_stroke(feather_x, feather_yy, feather_ang + 90, feather_len * 0.72, -22,
                    0.8, state_high, 0.7, -0.4);
                for (var feather_branch = 0; feather_branch < 2; feather_branch++)
                {
                    var branch_u = 0.35 + feather_branch * 0.28;
                    var branch_x = feather_x + lengthdir_x(feather_len * branch_u, feather_ang - 90);
                    var branch_y = feather_yy + lengthdir_y(feather_len * branch_u, feather_ang - 90);
                    _state_paint_stroke(branch_x, branch_y, feather_ang + (feather_branch == 0 ? 4 : 176),
                        11 + feather_branch * 4, 14, 1.5, wind_cols[(feather_i + feather_branch + 1) mod 4],
                        0.72, 0.2);
                }
            }

            // 回合开始生成风刃时，风庭向内收束并闪亮，随后恢复常态。
            if (wind_pulse > 0)
            {
                _state_paint_stroke(state_x, wind_y - 3, 18 + state_t * 9, 37, 12,
                    3.0, state_high, 0.95, 0.8);
                _state_paint_stroke(state_x - 8, wind_y + 2, 342 - state_t * 7, 27, -16,
                    2.0, wind_cols[1], 0.9, -0.7);
                draw_set_alpha(0.3 + wind_pulse * 0.24);
                draw_set_color(state_high);
                draw_circle(state_x, wind_y - 3, 3 + wind_pulse * 2, false);
            }
        }
        break;

        case 52: // 聚精会神：收束的金色光流，中心像一枚凝住的光核
        {
            var focus_y = state_y - 12;
            for (var focus_i = 0; focus_i < 3; focus_i++)
            {
                var focus_ang = state_rot * (focus_i mod 2 == 0 ? 0.35 : -0.28) + focus_i * 120;
                _state_paint_stroke(state_x + lengthdir_x(5, focus_ang), focus_y + lengthdir_y(2, focus_ang),
                                    focus_ang + 20, 46 - focus_i * 5, 58, 3.6 - focus_i * 0.45,
                                    state_color, 0.68, focus_i * 0.55);
            }
            _state_paint_stroke(state_x, focus_y, 90, 24, 18, 2.8, state_high, 0.95, 0.1);
            draw_set_alpha(0.28 + state_pulse * 0.2);
            draw_set_color(state_color);
            draw_circle(state_x, focus_y, 13 + state_breathe * 3 + state_pulse * 3, false);
            draw_set_alpha(0.9);
            draw_set_color(state_high);
            draw_circle(state_x, focus_y, 4.2 + state_pulse * 1.4, false);
        }
        break;

        default:
            _state_paint_stroke(state_x, state_y - 10, state_rot * 20, 25, 35, 2.0, state_color, 0.65, 0.4);
        break;
    }

    // 触发瞬间用一笔扩散的亮色飞白强调，不再弹出机械圆环。
    if (state_pulse > 0)
    {
        _state_paint_stroke(state_x + sin(state_t) * 4, state_y - 12, state_rot * 25,
                            34 + (1 - state_fx_draw.pulse / 18) * 25, 75, 2.4 + state_pulse,
                            state_high, state_pulse * 0.72, 0.8);
    }
}
draw_set_alpha(1);
draw_set_color(c_white);

// 粒子系统绘制（在 card_vfx 之后）
// 使用加法混合模式实现真正的发光效果
// ============================================================
if (array_length(vfx_particles) > 0)
{
    // 先绘制发光类型的粒子（加法混合模式）
    gpu_set_blendmode(1);
    for (var pdi = 0; pdi < array_length(vfx_particles); pdi++)
    {
        var pp = vfx_particles[pdi];
        var life_ratio = pp.life / pp.max_life;
        var fade_alpha = clamp(life_ratio, 0, 1);
        
        // 发光粒子：加法混合，点光源
        if (pp.type == "glow")
        {
            draw_set_alpha(fade_alpha * 0.6);
            draw_set_color(pp.color);
            draw_circle(pp.x, pp.y, pp.size * 2.5 * fade_alpha, false);
            
            draw_set_alpha(fade_alpha);
            draw_circle(pp.x, pp.y, pp.size * 1.2 * fade_alpha, false);
        }
    }
    
    // 恢复正常混合模式
    gpu_set_blendmode(0);
    
    // 再绘制常规粒子（火焰、风、冰等）
    for (var pdi2 = 0; pdi2 < array_length(vfx_particles); pdi2++)
    {
        var pp2 = vfx_particles[pdi2];
        var life_ratio2 = pp2.life / pp2.max_life;
        var fade_alpha2 = clamp(life_ratio2, 0, 1);
        
        if (pp2.type == "glow") continue;
        
        var px = pp2.x;
        var py = pp2.y;
        var psize = pp2.size * (0.5 + fade_alpha2 * 0.5);
        
        // 火焰粒子：根据 life 变化颜色
        if (pp2.type == "fire")
        {
            if (life_ratio2 > 0.6)
            {
                draw_set_alpha(fade_alpha2);
                draw_set_color(make_color_rgb(255, 180, 40));
                draw_circle(px, py, psize, false);
                draw_set_alpha(fade_alpha2 * 0.5);
                draw_set_color(make_color_rgb(255, 235, 120));
                draw_circle(px, py, psize * 0.5, false);
            }
            else
            {
                draw_set_alpha(fade_alpha2 * 0.9);
                draw_set_color(make_color_rgb(255, 100, 25));
                draw_circle(px, py, psize * 1.2, false);
                draw_set_alpha(fade_alpha2);
                draw_set_color(make_color_rgb(255, 180, 50));
                draw_circle(px, py, psize * 0.8, false);
            }
        }
        // 风刃粒子：青色/白色
        else if (pp2.type == "wind")
        {
            draw_set_alpha(fade_alpha2 * 0.7);
            draw_set_color(make_color_rgb(130, 230, 255));
            draw_circle(px, py, psize, false);
            draw_set_alpha(fade_alpha2);
            draw_set_color(c_white);
            draw_circle(px, py, psize * 0.5, false);
        }
        // 冰粒子：蓝色/白色
        else if (pp2.type == "ice")
        {
            draw_set_alpha(fade_alpha2 * 0.8);
            draw_set_color(make_color_rgb(120, 200, 255));
            draw_circle(px, py, psize, false);
            draw_set_alpha(fade_alpha2);
            draw_set_color(c_white);
            draw_circle(px, py, psize * 0.4, false);
        }
        else
        {
            draw_set_alpha(fade_alpha2);
            draw_set_color(c_white);
            draw_circle(px, py, psize, false);
        }
    }
}

// 消耗牌燃烧退场：卡牌保持原尺寸，焦化边界从底部持续向上推进。
for (var exhaust_draw_i = 0; exhaust_draw_i < array_length(exhaust_anims); exhaust_draw_i++)
{
    var ex = exhaust_anims[exhaust_draw_i];
    if (!instance_exists(ex.card)) continue;
    var ep = clamp(ex.timer / ex.duration, 0, 1);
    var burn_spr = card_get_rarity_sprite(ex.card, ex.card.sprite_index);
    var card_w = sprite_get_width(burn_spr) * ex.sx;
    var card_h = sprite_get_height(burn_spr) * ex.sy;
    var half_w = card_w * 0.5;
    var half_h = card_h * 0.5;

    // 前段只让火焰开始舔舐底边；中段快速向上吞噬；末段才整体淡出。
    var burn_progress = clamp((ep - 0.04) / 0.82, 0, 1);
    var burn_ease = burn_progress * burn_progress * (3 - 2 * burn_progress);
    var card_fade = 1 - clamp((ep - 0.84) / 0.16, 0, 1);
    // 将循环中的动画记录显式复制到实例变量，避免匿名函数把 ex 误解析为实例变量。
    self.burn_ex_x = ex.x;
    self.burn_ex_y = ex.y;
    self.burn_ex_angle = ex.angle;
    self.burn_y = self.burn_ex_y - 2 * burn_ease;
    var burn_alpha = card_fade * (0.96 + 0.04 * sin(ex.timer * 0.42));

    // 卡面不再缩小：完整绘制原卡，下面再用焦黑区域逐步覆盖。
    draw_set_alpha(burn_alpha);
    draw_sprite_ext(burn_spr, ex.card.image_index, ex.x, burn_y,
        ex.sx, ex.sy, ex.angle, c_white, 1);
    card_draw_text(ex.card, burn_spr, ex.x, burn_y, ex.sx, ex.sy, ex.angle);
    card_draw_merge_frame(ex.card, burn_spr, ex.x, burn_y, ex.sx, ex.sy, ex.angle);

    // 局部坐标随卡牌旋转，保证焦化边缘与卡面方向一致。
    var burn_transform = function(_lx, _ly)
    {
        return [
            self.burn_ex_x + lengthdir_x(_lx, self.burn_ex_angle) - lengthdir_y(_ly, self.burn_ex_angle),
            self.burn_y + lengthdir_y(_lx, self.burn_ex_angle) + lengthdir_x(_ly, self.burn_ex_angle)
        ];
    };

    // 焦黑部分由多段不规则斜面组成，顶部不是一条平直的遮罩线。
    var burn_segments = 14;
    var burn_top = half_h - card_h * burn_ease;
    for (var burn_seg = 0; burn_seg < burn_segments; burn_seg++)
    {
        var u1 = burn_seg / burn_segments;
        var u2 = (burn_seg + 1) / burn_segments;
        var lx1 = -half_w + card_w * u1;
        var lx2 = -half_w + card_w * u2;
        var jag1 = sin(ex.timer * 0.31 + burn_seg * 1.73) * (4 + 5 * burn_progress);
        var jag2 = sin(ex.timer * 0.31 + (burn_seg + 1) * 1.73) * (4 + 5 * burn_progress);
        var ly1 = burn_top + jag1;
        var ly2 = burn_top + jag2;
        var p1 = burn_transform(lx1, ly1);
        var p2 = burn_transform(lx2, ly2);
        var p3 = burn_transform(lx2, half_h + 2);
        var p4 = burn_transform(lx1, half_h + 2);

        draw_set_alpha(burn_alpha * 0.96);
        draw_set_color(make_color_rgb(42, 31, 27));
        draw_triangle(p1[0], p1[1], p2[0], p2[1], p3[0], p3[1], false);
        draw_triangle(p1[0], p1[1], p3[0], p3[1], p4[0], p4[1], false);

        // 焦黑表面保留暗红余温和细碎烧蚀纹，不铺成纯黑色块。
        if (burn_seg mod 2 == 0)
        {
            var sx1 = lerp(lx1, lx2, 0.28);
            var sy1 = lerp(ly1, half_h - 4, 0.42);
            var sx2 = lerp(lx1, lx2, 0.76);
            var sy2 = lerp(ly2, half_h - 2, 0.58);
            var sp1 = burn_transform(sx1, sy1);
            var sp2 = burn_transform(sx2, sy2);
            draw_set_alpha(burn_alpha * 0.48);
            draw_set_color(make_color_rgb(125, 57, 31));
            draw_line_width(sp1[0], sp1[1], sp2[0], sp2[1], 1.4);
        }
    }

    // 火焰沿整条燃烧前沿向上翻卷：根部宽、尖端细，彼此高度与节奏不同。
    for (var flame_i = 0; flame_i < 11; flame_i++)
    {
        var flame_u = (flame_i + 0.5) / 11;
        var flame_lx = -half_w + card_w * flame_u;
        var flame_wave = sin(ex.timer * 0.38 + flame_i * 1.61) * 5;
        var flame_base_y = burn_top + sin(ex.timer * 0.31 + flame_i * 1.73) * (4 + 5 * burn_progress);
        var flame_height = (12 + (flame_i mod 4) * 5) * (0.35 + burn_progress * 0.85);
        var flame_sway = sin(ex.timer * 0.47 + flame_i * 2.1) * (4 + burn_progress * 5);
        var f1 = burn_transform(flame_lx - 8, flame_base_y + 5);
        var f2 = burn_transform(flame_lx + 8, flame_base_y + 5);
        var f3 = burn_transform(flame_lx + flame_sway + flame_wave, flame_base_y - flame_height);
        draw_set_alpha(burn_alpha * 0.88);
        draw_set_color(make_color_rgb(190, 54, 23));
        draw_triangle(f1[0], f1[1], f2[0], f2[1], f3[0], f3[1], false);

        var inner1 = burn_transform(flame_lx - 4, flame_base_y + 2);
        var inner2 = burn_transform(flame_lx + 4, flame_base_y + 2);
        var inner3 = burn_transform(flame_lx + flame_sway * 0.62, flame_base_y - flame_height * 0.72);
        draw_set_alpha(burn_alpha * 0.92);
        draw_set_color(make_color_rgb(255, 133, 35));
        draw_triangle(inner1[0], inner1[1], inner2[0], inner2[1],
            inner3[0], inner3[1], false);

        var core1 = burn_transform(flame_lx - 1.8, flame_base_y - 1);
        var core2 = burn_transform(flame_lx + 1.8, flame_base_y - 1);
        var core3 = burn_transform(flame_lx + flame_sway * 0.35, flame_base_y - flame_height * 0.43);
        draw_set_alpha(burn_alpha * 0.86);
        draw_set_color(make_color_rgb(255, 220, 126));
        draw_triangle(core1[0], core1[1], core2[0], core2[1],
            core3[0], core3[1], false);
    }

    // 卡牌边缘偶尔卷起细小纸屑，随后化成向上的暗红余烬。
    for (var ember_i = 0; ember_i < 7; ember_i++)
    {
        var ember_u = frac(ember_i * 0.173 + ex.timer * 0.019);
        var ember_lx = -half_w * 0.82 + card_w * ember_u;
        var ember_ly = burn_top - 5 - ((ex.timer * (0.72 + (ember_i mod 3) * 0.16) + ember_i * 11) mod 30);
        var ember_pt = burn_transform(ember_lx + sin(ex.timer * 0.22 + ember_i) * 5, ember_ly);
        draw_set_alpha(burn_alpha * (0.72 - (ember_i mod 3) * 0.12));
        draw_set_color((ember_i mod 2 == 0) ? make_color_rgb(255, 174, 72) : make_color_rgb(190, 75, 38));
        draw_circle(ember_pt[0], ember_pt[1], 1.5 + (ember_i mod 2), false);
    }
}

// 恢复原始 GUI 矩阵，避免影响其他 Draw GUI 对象
matrix_set(matrix_world, _gui_matrix_before_shake);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
