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
        // 构筑禁咒：封印结构从脚下逐层刻入空间，像一座正在完成的禁忌仪式。
        case "forbidden_construct":
        {
            var fc_p = clamp(t, 0, 1);
            var fc_fade = 1 - clamp((fc_p - 0.82) / 0.18, 0, 1);
            var fc_x = fx.tx;
            var fc_y = fx.ty + 26;
            var fc_r = 42 + 78 * clamp(fc_p / 0.72, 0, 1);
            draw_set_alpha(alpha * fc_fade * 0.18);
            draw_set_color(make_color_rgb(116, 45, 153));
            draw_ellipse(fc_x - fc_r * 1.35, fc_y - 16, fc_x + fc_r * 1.35, fc_y + 20, false);
            for (var fc_layer = 0; fc_layer < 3; fc_layer++)
            {
                var fc_lr = fc_r * (0.56 + fc_layer * 0.27);
                var fc_rot = fc_p * (fc_layer mod 2 == 0 ? 78 : -54) + fc_layer * 21;
                draw_set_alpha(alpha * fc_fade * (0.78 - fc_layer * 0.13));
                draw_set_color(fc_layer == 1 ? make_color_rgb(190, 105, 232) : make_color_rgb(105, 58, 157));
                _draw_vfx_ellipse_arc(fc_x, fc_y, fc_lr, fc_lr * 0.38, fc_rot + 18, fc_rot + 154, 2.1 - fc_layer * 0.35);
                _draw_vfx_ellipse_arc(fc_x, fc_y, fc_lr, fc_lr * 0.38, fc_rot + 204, fc_rot + 342, 2.1 - fc_layer * 0.35);
            }
            // 八道不等长封印刻线由外向内逐段点亮。
            for (var fc_spoke = 0; fc_spoke < 8; fc_spoke++)
            {
                var fc_a = fc_spoke * 45 + fc_p * 24;
                var fc_in = fc_r * 0.62;
                var fc_out = fc_r * (0.84 + 0.12 * sin(fc_spoke * 2.4));
                var fc_x1 = fc_x + lengthdir_x(fc_in, fc_a);
                var fc_y1 = fc_y + lengthdir_y(fc_in * 0.42, fc_a);
                var fc_x2 = fc_x + lengthdir_x(fc_out, fc_a);
                var fc_y2 = fc_y + lengthdir_y(fc_out * 0.42, fc_a);
                draw_set_alpha(alpha * fc_fade * 0.78);
                draw_set_color(make_color_rgb(208, 147, 244));
                draw_line_width(fc_x1, fc_y1, fc_x2, fc_y2, 2.1);
                draw_circle(fc_x2, fc_y2, 2.4, false);
            }
            // 三枚悬浮封印楔片逐一落位，强调仪式正在被构筑。
            for (var fc_seal = 0; fc_seal < 3; fc_seal++)
            {
                var fc_a2 = fc_seal * 120 - 90 + fc_p * 18;
                var fc_sx = fc_x + lengthdir_x(fc_r * 0.72, fc_a2);
                var fc_sy = fc_y + lengthdir_y(fc_r * 0.30, fc_a2) - (1 - fc_p) * 34;
                draw_set_alpha(alpha * fc_fade * 0.86);
                draw_set_color(make_color_rgb(73, 38, 108));
                draw_triangle(fc_sx, fc_sy - 12, fc_sx - 8, fc_sy + 8, fc_sx + 8, fc_sy + 8, false);
                draw_set_color(make_color_rgb(220, 165, 246));
                draw_line_width(fc_sx, fc_sy - 8, fc_sx, fc_sy + 5, 1.5);
            }
        }
        break;

        // 调动元素：火、水、风、土四种实体从不同高度进入，围绕施法者建立元素阵列。
        case "forbidden_elements":
        {
            var fe_p = clamp(t, 0, 1);
            var fe_fade = 1 - clamp((fe_p - 0.86) / 0.14, 0, 1);
            var fe_x = fx.tx;
            var fe_y = fx.ty - 54;
            var fe_ease = fe_p * fe_p * (3 - 2 * fe_p);
            var fe_angles = [-145, -55, 35, 145];
            for (var fe_i = 0; fe_i < 4; fe_i++)
            {
                var fe_a = fe_angles[fe_i] + sin(fe_p * 5 + fe_i) * 8;
                var fe_dist = lerp(150, 82, fe_ease);
                var fe_ex = fe_x + lengthdir_x(fe_dist, fe_a);
                var fe_ey = fe_y + lengthdir_y(fe_dist * 0.72, fe_a);
                var fe_bob = sin(fe_p * 9 + fe_i * 1.7) * 5;
                fe_ey += fe_bob;
                var fe_size = 1 + 0.12 * sin(fe_p * 8 + fe_i);
                draw_set_alpha(alpha * fe_fade * 0.25);
                draw_set_color(make_color_rgb(28, 34, 48));
                draw_ellipse(fe_ex - 20, fe_ey + 24, fe_ex + 20, fe_ey + 31, false);
                if (fe_i == 0)
                {
                    // 火：双层卷焰与亮色焰芯。
                    draw_set_alpha(alpha * fe_fade * 0.92);
                    draw_set_color(make_color_rgb(176, 47, 24));
                    draw_triangle(fe_ex - 18 * fe_size, fe_ey + 18, fe_ex - 8, fe_ey - 8, fe_ex + 5, fe_ey - 32, false);
                    draw_triangle(fe_ex - 8, fe_ey - 8, fe_ex + 20 * fe_size, fe_ey + 15, fe_ex + 5, fe_ey - 32, false);
                    draw_set_color(make_color_rgb(255, 133, 43));
                    draw_triangle(fe_ex - 9, fe_ey + 13, fe_ex - 2, fe_ey - 5, fe_ex + 7, fe_ey - 23, false);
                    draw_set_color(make_color_rgb(255, 226, 145));
                    draw_line_width(fe_ex + 1, fe_ey + 8, fe_ex + 6, fe_ey - 17, 2.2);
                }
                else if (fe_i == 1)
                {
                    // 水：带暗侧面的悬浮水滴与两道折射弧。
                    draw_set_alpha(alpha * fe_fade * 0.90);
                    draw_set_color(make_color_rgb(38, 91, 157));
                    draw_triangle(fe_ex, fe_ey - 30, fe_ex - 20, fe_ey + 4, fe_ex + 15, fe_ey + 18, false);
                    draw_set_color(make_color_rgb(91, 177, 231));
                    draw_triangle(fe_ex, fe_ey - 30, fe_ex - 20, fe_ey + 4, fe_ex + 2, fe_ey + 13, false);
                    draw_set_color(make_color_rgb(205, 239, 255));
                    draw_line_width(fe_ex - 8, fe_ey + 1, fe_ex + 2, fe_ey - 17, 2);
                    _draw_vfx_ellipse_arc(fe_ex, fe_ey + 3, 21, 10, 205, 335, 1.4);
                }
                else if (fe_i == 2)
                {
                    // 风：三片弯曲羽翼绕着空腔旋转，不用闪电符号。
                    draw_set_alpha(alpha * fe_fade * 0.85);
                    draw_set_color(make_color_rgb(83, 151, 171));
                    _draw_vfx_ellipse_arc(fe_ex, fe_ey, 27, 13, 195 + fe_p * 120, 330 + fe_p * 120, 5);
                    draw_set_color(make_color_rgb(180, 232, 230));
                    _draw_vfx_ellipse_arc(fe_ex, fe_ey, 21, 8, 205 + fe_p * 120, 318 + fe_p * 120, 2);
                    draw_line_width(fe_ex - 23, fe_ey + 3, fe_ex - 3, fe_ey - 17, 2);
                    draw_line_width(fe_ex - 3, fe_ey - 17, fe_ex + 18, fe_ey - 4, 2);
                }
                else
                {
                    // 土：有厚度的岩晶，暗侧面与正面切面分离。
                    draw_set_alpha(alpha * fe_fade * 0.92);
                    draw_set_color(make_color_rgb(91, 75, 57));
                    draw_triangle(fe_ex - 18, fe_ey + 16, fe_ex - 4, fe_ey - 26, fe_ex + 20, fe_ey + 10, false);
                    draw_set_color(make_color_rgb(173, 145, 101));
                    draw_triangle(fe_ex - 18, fe_ey + 16, fe_ex - 4, fe_ey - 26, fe_ex + 4, fe_ey + 18, false);
                    draw_set_color(make_color_rgb(224, 203, 155));
                    draw_line_width(fe_ex - 4, fe_ey - 21, fe_ex + 4, fe_ey + 12, 2);
                }
            }
            // 四股不同材质的轨迹分别落向角色周围，不合并成同色光束。
            for (var fe_trail = 0; fe_trail < 4; fe_trail++)
            {
                var fe_a3 = fe_angles[fe_trail];
                var fe_sx = fe_x + lengthdir_x(210, fe_a3);
                var fe_sy = fe_y + lengthdir_y(150, fe_a3);
                var fe_ex2 = fe_x + lengthdir_x(94, fe_a3);
                var fe_ey2 = fe_y + lengthdir_y(68, fe_a3);
                draw_set_alpha(alpha * fe_fade * 0.35);
                if (fe_trail == 0)
                    draw_set_color(make_color_rgb(255, 142, 58));
                else if (fe_trail == 1)
                    draw_set_color(make_color_rgb(105, 194, 245));
                else if (fe_trail == 2)
                    draw_set_color(make_color_rgb(174, 226, 225));
                else
                    draw_set_color(make_color_rgb(190, 163, 117));
                draw_line_width(fe_sx, fe_sy, fe_ex2, fe_ey2, 2.2);
            }
        }
        break;

        // 吟唱禁咒：四层法阵逐级升起，四枚禁咒印记悬停在不同深度。
        case "forbidden_incantation":
        {
            var fi_p = clamp(t, 0, 1);
            var fi_fade = 1 - clamp((fi_p - 0.84) / 0.16, 0, 1);
            var fi_x = fx.tx;
            var fi_y = fx.ty - 92;
            var fi_open = clamp(fi_p / 0.68, 0, 1);
            for (var fi_layer = 0; fi_layer < 4; fi_layer++)
            {
                var fi_r = 42 + fi_layer * 24;
                var fi_rot = fi_p * (fi_layer mod 2 == 0 ? 72 : -96) + fi_layer * 17;
                draw_set_alpha(alpha * fi_fade * (0.72 - fi_layer * 0.10));
                draw_set_color(fi_layer mod 2 == 0 ? make_color_rgb(178, 111, 220) : make_color_rgb(112, 76, 163));
                _draw_vfx_ellipse_arc(fi_x, fi_y + fi_layer * 7, fi_r * fi_open, fi_r * 0.32 * fi_open,
                    fi_rot + 8, fi_rot + 156, 2.0);
                _draw_vfx_ellipse_arc(fi_x, fi_y + fi_layer * 7, fi_r * fi_open, fi_r * 0.32 * fi_open,
                    fi_rot + 196, fi_rot + 350, 2.0);
            }
            for (var fi_sig = 0; fi_sig < 4; fi_sig++)
            {
                var fi_a = fi_sig * 90 - 45 + fi_p * (fi_sig mod 2 == 0 ? 22 : -18);
                var fi_dist = lerp(138, 104, fi_open);
                var fi_sx = fi_x + lengthdir_x(fi_dist, fi_a);
                var fi_sy = fi_y + lengthdir_y(fi_dist * 0.54, fi_a);
                draw_set_alpha(alpha * fi_fade * 0.90);
                if (fi_sig == 0)
                {
                    draw_set_color(make_color_rgb(255, 143, 57));
                    draw_triangle(fi_sx, fi_sy - 15, fi_sx - 12, fi_sy + 10, fi_sx + 12, fi_sy + 10, false);
                    draw_set_color(make_color_rgb(255, 225, 143));
                    draw_line_width(fi_sx, fi_sy + 6, fi_sx, fi_sy - 9, 2);
                }
                else if (fi_sig == 1)
                {
                    draw_set_color(make_color_rgb(102, 185, 237));
                    draw_triangle(fi_sx, fi_sy - 16, fi_sx - 13, fi_sy + 7, fi_sx + 13, fi_sy + 7, false);
                    draw_set_color(make_color_rgb(207, 241, 255));
                    _draw_vfx_ellipse_arc(fi_sx, fi_sy, 13, 6, 200, 340, 1.8);
                }
                else if (fi_sig == 2)
                {
                    draw_set_color(make_color_rgb(154, 218, 214));
                    _draw_vfx_ellipse_arc(fi_sx, fi_sy, 17, 8, 205 + fi_p * 100, 335 + fi_p * 100, 3);
                    draw_set_color(make_color_rgb(224, 250, 242));
                    draw_line_width(fi_sx - 12, fi_sy + 3, fi_sx + 12, fi_sy - 3, 1.6);
                }
                else
                {
                    draw_set_color(make_color_rgb(180, 153, 111));
                    draw_triangle(fi_sx, fi_sy - 15, fi_sx - 14, fi_sy + 9, fi_sx + 14, fi_sy + 9, false);
                    draw_set_color(make_color_rgb(238, 215, 170));
                    draw_line_width(fi_sx, fi_sy - 11, fi_sx, fi_sy + 6, 2);
                }
            }
            draw_set_alpha(alpha * fi_fade * 0.68);
            draw_set_color(make_color_rgb(226, 198, 248));
            draw_circle(fi_x, fi_y, 4 + 3 * sin(fi_p * pi), false);
        }
        break;

        // 炎息：日核沿战场纵深飞向敌人；以实体焰层、偏心熔核和撕裂尾焰表现高速聚能。
        case "forbidden_solar_breath":
        {
            var fs_p = clamp(t, 0, 1);
            var fs_w = display_get_gui_width();
            var fs_h = display_get_gui_height();

            var fs_sx = clamp(fx.sx / max(1, room_width), 0, 1) * fs_w + 34;
            var fs_sy = clamp(fx.sy / max(1, room_height), 0, 1) * fs_h - 36;
            var fs_tx = clamp(fx.tx / max(1, room_width), 0, 1) * fs_w;
            var fs_ty = clamp(fx.ty / max(1, room_height), 0, 1) * fs_h - 22;

            var fs_flight = clamp(fs_p / 0.48, 0, 1);
            var fs_flight_ease = 1 - power(1 - fs_flight, 3);
            var fs_flash = clamp((fs_p - 0.48) / 0.10, 0, 1);
            var fs_cloud_p = clamp((fs_p - 0.58) / 0.42, 0, 1);
            var fs_cloud_ease = fs_cloud_p * fs_cloud_p * (3 - 2 * fs_cloud_p);
            var fs_x = lerp(fs_sx, fs_tx, fs_flight_ease);
            var fs_y = lerp(fs_sy, fs_ty, fs_flight_ease);
            var fs_dir = point_direction(fs_sx, fs_sy, fs_tx, fs_ty);
            var fs_perp = fs_dir + 90;
            var fs_core = lerp(13, 31, fs_flight);

            // 全屏压暗并向目标位置聚焦，避免火球看起来朝着玩家视角飞来。
            draw_set_alpha(alpha * (0.18 + 0.22 * fs_flight));
            draw_set_color(c_black);
            draw_rectangle(0, 0, fs_w, fs_h, false);

            if (fs_p < 0.50)
            {
                var fs_tail = lerp(90, fs_w * 0.24, fs_flight);
                var fs_wide = lerp(7, 24, fs_flight);
                var fs_back_x = fs_x - lengthdir_x(fs_tail, fs_dir);
                var fs_back_y = fs_y - lengthdir_y(fs_tail, fs_dir);

                // 三层收束尾焰：外层暗红、主焰橙金、中心近白，宽度沿飞行方向变化。
                draw_set_alpha(alpha * 0.42);
                draw_set_color(make_color_rgb(105, 25, 17));
                draw_triangle(fs_x, fs_y,
                    fs_back_x + lengthdir_x(fs_wide * 1.8, fs_perp), fs_back_y + lengthdir_y(fs_wide * 1.8, fs_perp),
                    fs_back_x - lengthdir_x(fs_wide * 1.8, fs_perp), fs_back_y - lengthdir_y(fs_wide * 1.8, fs_perp), false);
                draw_set_alpha(alpha * 0.76);
                draw_set_color(make_color_rgb(219, 62, 19));
                draw_triangle(fs_x, fs_y,
                    fs_back_x + lengthdir_x(fs_wide, fs_perp), fs_back_y + lengthdir_y(fs_wide, fs_perp),
                    fs_back_x - lengthdir_x(fs_wide, fs_perp), fs_back_y - lengthdir_y(fs_wide, fs_perp), false);
                draw_set_alpha(alpha * 0.92);
                draw_set_color(make_color_rgb(255, 160, 49));
                draw_triangle(fs_x, fs_y,
                    fs_back_x + lengthdir_x(fs_wide * 0.36, fs_perp), fs_back_y + lengthdir_y(fs_wide * 0.36, fs_perp),
                    fs_back_x - lengthdir_x(fs_wide * 0.36, fs_perp), fs_back_y - lengthdir_y(fs_wide * 0.36, fs_perp), false);

                // 尾焰不是三根直线：多条不同长度的熔流在路径上扭曲、分叉。
                for (var fs_stream = 0; fs_stream < 9; fs_stream++)
                {
                    var fs_u = 0.18 + fs_stream * 0.085;
                    var fs_side = sin(fs_stream * 2.31 + fs_p * 15) * fs_wide * (0.35 + fs_stream * 0.06);
                    var fs_len = fs_tail * (0.42 + 0.055 * (fs_stream mod 5));
                    var fs_ax = fs_x - lengthdir_x(fs_tail * fs_u, fs_dir) + lengthdir_x(fs_side, fs_perp);
                    var fs_ay = fs_y - lengthdir_y(fs_tail * fs_u, fs_dir) + lengthdir_y(fs_side, fs_perp);
                    var fs_bx = fs_ax - lengthdir_x(fs_len * 0.42, fs_dir) + lengthdir_x(fs_side * 0.34, fs_perp);
                    var fs_by = fs_ay - lengthdir_y(fs_len * 0.42, fs_dir) + lengthdir_y(fs_side * 0.34, fs_perp);
                    draw_set_alpha(alpha * (0.30 + 0.06 * (fs_stream mod 4)));
                    draw_set_color(fs_stream mod 3 == 0 ? make_color_rgb(255, 224, 151) : make_color_rgb(255, 105, 28));
                    draw_line_width(fs_ax, fs_ay, fs_bx, fs_by, 1.4 + (fs_stream mod 3));
                }

                // 日核的火舌沿外缘不规则翻卷，尺寸与角度各不相同。
                for (var fs_flame = 0; fs_flame < 16; fs_flame++)
                {
                    var fs_a = fs_flame * 22.5 + sin(fs_p * 18 + fs_flame * 1.7) * 9;
                    var fs_len = fs_core * (1.05 + 0.48 * (0.5 + 0.5 * sin(fs_flame * 2.7 + fs_p * 12)));
                    var fs_root_x = fs_x + lengthdir_x(fs_core * 0.70, fs_a);
                    var fs_root_y = fs_y + lengthdir_y(fs_core * 0.70, fs_a);
                    var fs_tip_x = fs_x + lengthdir_x(fs_core + fs_len, fs_a + sin(fs_flame * 1.9 + fs_p * 10) * 10);
                    var fs_tip_y = fs_y + lengthdir_y(fs_core + fs_len, fs_a + sin(fs_flame * 1.9 + fs_p * 10) * 10);
                    var fs_side_w = fs_core * (0.22 + 0.08 * (fs_flame mod 3));
                    draw_set_alpha(alpha * 0.82);
                    draw_set_color(fs_flame mod 3 == 0 ? make_color_rgb(183, 42, 18) : make_color_rgb(255, 105, 25));
                    draw_triangle(fs_root_x + lengthdir_x(fs_side_w, fs_a + 90),
                        fs_root_y + lengthdir_y(fs_side_w, fs_a + 90),
                        fs_root_x + lengthdir_x(fs_side_w, fs_a - 90),
                        fs_root_y + lengthdir_y(fs_side_w, fs_a - 90),
                        fs_tip_x, fs_tip_y, false);
                }

                // 多层实心日核：暗色背面、熔金外壳、炽白内核与偏心高光，形成体积而非空心圆圈。
                draw_set_alpha(alpha * 0.34);
                draw_set_color(make_color_rgb(91, 24, 17));
                draw_circle(fs_x + 3, fs_y + 5, fs_core * 1.42, true);
                draw_set_alpha(alpha * 0.96);
                draw_set_color(make_color_rgb(205, 49, 18));
                draw_circle(fs_x, fs_y, fs_core * 1.24, true);
                draw_set_color(make_color_rgb(255, 105, 24));
                draw_circle(fs_x - fs_core * 0.08, fs_y - fs_core * 0.06, fs_core * 0.96, true);
                draw_set_color(make_color_rgb(255, 191, 75));
                draw_circle(fs_x - fs_core * 0.16, fs_y - fs_core * 0.18, fs_core * 0.68, true);
                draw_set_color(make_color_rgb(255, 238, 190));
                draw_circle(fs_x - fs_core * 0.20, fs_y - fs_core * 0.22, fs_core * 0.39, true);
                draw_set_color(c_white);
                draw_circle(fs_x - fs_core * 0.25, fs_y - fs_core * 0.28, fs_core * 0.17, true);

                // 表面熔流：沿日核弧面切过的亮纹，避免单一平面圆球。
                for (var fs_vein = 0; fs_vein < 6; fs_vein++)
                {
                    var fs_va = fs_vein * 57 + fs_p * 110;
                    var fs_vx1 = fs_x + lengthdir_x(fs_core * 0.42, fs_va);
                    var fs_vy1 = fs_y + lengthdir_y(fs_core * 0.42, fs_va);
                    var fs_vx2 = fs_x + lengthdir_x(fs_core * 0.86, fs_va + 24);
                    var fs_vy2 = fs_y + lengthdir_y(fs_core * 0.86, fs_va + 24);
                    draw_set_alpha(alpha * 0.70);
                    draw_set_color(make_color_rgb(255, 231, 160));
                    draw_line_width(fs_vx1, fs_vy1, fs_vx2, fs_vy2, 1.5);
                }
            }


                if (fs_p < 0.50)
                {
                // 熔壳切面：用不规则楔形片覆盖日核表面，明暗交替形成球体的受光转折。
                for (var fs_plate = 0; fs_plate < 12; fs_plate++)
                {
                    var fs_pa = fs_plate * 30 + sin(fs_p * 9 + fs_plate * 1.4) * 7;
                    var fs_pb = fs_pa + 13 + (fs_plate mod 3) * 4;
                    var fs_pr = fs_core * (0.72 + 0.12 * sin(fs_plate * 2.2));
                    var fs_p1x = fs_x + lengthdir_x(fs_pr, fs_pa);
                    var fs_p1y = fs_y + lengthdir_y(fs_pr, fs_pa);
                    var fs_p2x = fs_x + lengthdir_x(fs_pr * 0.78, fs_pb);
                    var fs_p2y = fs_y + lengthdir_y(fs_pr * 0.78, fs_pb);
                    var fs_p3x = fs_x + lengthdir_x(fs_core * 0.34, fs_pa + 18);
                    var fs_p3y = fs_y + lengthdir_y(fs_core * 0.34, fs_pa + 18);
                    draw_set_alpha(alpha * 0.46);
                    draw_set_color(fs_plate mod 3 == 0 ? make_color_rgb(133,31,18) :
                        (fs_plate mod 3 == 1 ? make_color_rgb(255,126,31) : make_color_rgb(255,197,83)));
                    draw_triangle(fs_p1x, fs_p1y, fs_p2x, fs_p2y, fs_p3x, fs_p3y, false);
                    draw_set_alpha(alpha * 0.58);
                    draw_set_color(make_color_rgb(255,226,153));
                    draw_line_width(fs_p1x, fs_p1y, fs_p3x, fs_p3y, 1.1);
                }

                // 日核周围的碎裂熔屑沿飞行方向拖曳，粒子具有不同距离和明暗层次。
                for (var fs_cinder = 0; fs_cinder < 15; fs_cinder++)
                {
                    var fs_ca = fs_cinder * 41 + fs_p * 260;
                    var fs_crad = fs_core * (1.35 + (fs_cinder mod 4) * 0.42);
                    var fs_cx = fs_x + lengthdir_x(fs_crad, fs_ca);
                    var fs_cy = fs_y + lengthdir_y(fs_crad * 0.68, fs_ca);
                    var fs_csize = 1.4 + (fs_cinder mod 4) * 0.9;
                    draw_set_alpha(alpha * (0.36 + (fs_cinder mod 3) * 0.16));
                    draw_set_color(fs_cinder mod 3 == 0 ? c_white : make_color_rgb(255,139,45));
                    draw_circle(fs_cx, fs_cy, fs_csize, true);
                    draw_line_width(fs_cx, fs_cy,
                        fs_cx - lengthdir_x(fs_csize * 3.2, fs_dir),
                        fs_cy - lengthdir_y(fs_csize * 3.2, fs_dir), 1);
                }


                    // 核心补光层：在所有熔壳切面之后重新填实中心，确保火球不会露出空洞。
                    draw_set_alpha(alpha * 0.96);
                    draw_set_color(make_color_rgb(173, 35, 13));
                    draw_circle(fs_x, fs_y, fs_core * 0.78, true);
                    draw_set_alpha(alpha * 0.98);
                    draw_set_color(make_color_rgb(255, 91, 20));
                    draw_ellipse(fs_x - fs_core * 0.76, fs_y - fs_core * 0.69,
                        fs_x + fs_core * 0.68, fs_y + fs_core * 0.71, true);
                    draw_set_alpha(alpha * 0.98);
                    draw_set_color(make_color_rgb(255, 166, 48));
                    draw_ellipse(fs_x - fs_core * 0.58, fs_y - fs_core * 0.57,
                        fs_x + fs_core * 0.47, fs_y + fs_core * 0.53, true);
                    draw_set_alpha(alpha);
                    draw_set_color(make_color_rgb(255, 226, 133));
                    draw_ellipse(fs_x - fs_core * 0.39, fs_y - fs_core * 0.42,
                        fs_x + fs_core * 0.28, fs_y + fs_core * 0.34, true);
                    draw_set_alpha(alpha);
                    draw_set_color(make_color_rgb(255, 250, 220));
                    draw_circle(fs_x - fs_core * 0.10, fs_y - fs_core * 0.12, fs_core * 0.22, true);
                    draw_set_alpha(alpha * 0.90);
                    draw_set_color(c_white);
                    draw_circle(fs_x - fs_core * 0.13, fs_y - fs_core * 0.17, fs_core * 0.10, true);

                    // 内部熔流从偏心白热核心向外分叉，填充球体内部而非只描边。
                    for (var fs_inner = 0; fs_inner < 7; fs_inner++)
                    {
                        var fs_ia = fs_inner * 51 + fs_p * 95;
                        var fs_ir = fs_core * (0.18 + (fs_inner mod 3) * 0.10);
                        var fs_ix1 = fs_x + lengthdir_x(fs_ir, fs_ia);
                        var fs_iy1 = fs_y + lengthdir_y(fs_ir * 0.75, fs_ia);
                        var fs_ix2 = fs_x + lengthdir_x(fs_core * (0.52 + (fs_inner mod 2) * 0.12), fs_ia + 23);
                        var fs_iy2 = fs_y + lengthdir_y(fs_core * (0.42 + (fs_inner mod 3) * 0.08), fs_ia + 23);
                        draw_set_alpha(alpha * 0.76);
                        draw_set_color(fs_inner mod 2 == 0 ? make_color_rgb(255,241,187) : make_color_rgb(255,190,75));
                        draw_line_width(fs_ix1, fs_iy1, fs_ix2, fs_iy2, 1.6 + (fs_inner mod 2));
                    }

                }

            // 命中前短促黑白断帧，闪光中心固定在敌方位置。
            if (fs_p >= 0.48 && fs_p < 0.58)
            {
                var fs_flash_step = floor((fs_p - 0.48) * 260);
                draw_set_alpha(alpha * 0.88);
                draw_set_color((fs_flash_step mod 2 == 0) ? c_white : c_black);
                draw_rectangle(0, 0, fs_w, fs_h, false);
                draw_set_alpha(alpha);
                draw_set_color(c_white);
                draw_circle(fs_tx, fs_ty, 24 + fs_flash * 92, true);
            }

            // 命中后形成蘑菇云：先冲击地表，再升起火柱与翻卷云帽。
            if (fs_p >= 0.58)
            {
                var fs_blast_alpha = alpha * (1 - fs_cloud_p * 0.30);
                var fs_ring_r = lerp(24, max(fs_w, fs_h) * 0.70, fs_cloud_ease);
                var fs_stem_h = lerp(24, fs_h * 0.70, fs_cloud_ease);
                var fs_cap_w = lerp(34, fs_w * 0.43, fs_cloud_ease);
                var fs_cap_h = lerp(22, fs_h * 0.22, fs_cloud_ease);
                var fs_ground_y = fs_ty + 12;
                var fs_cap_y = fs_ground_y - fs_stem_h;

                draw_set_alpha(fs_blast_alpha * 0.68);
                draw_set_color(make_color_rgb(255, 205, 115));
                draw_ellipse(fs_tx - fs_ring_r, fs_ground_y - fs_ring_r * 0.13,
                    fs_tx + fs_ring_r, fs_ground_y + fs_ring_r * 0.13, true);
                draw_set_alpha(fs_blast_alpha * 0.58);
                draw_set_color(make_color_rgb(193, 49, 18));
                draw_ellipse(fs_tx - fs_ring_r * 0.76, fs_ground_y - fs_ring_r * 0.08,
                    fs_tx + fs_ring_r * 0.76, fs_ground_y + fs_ring_r * 0.08, true);


                // 蘑菇云背后的厚重烟柱：先铺暗层，再叠冷灰烟团，给火焰云帽建立纵深。
                draw_set_alpha(fs_blast_alpha * 0.42);
                draw_set_color(make_color_rgb(54,43,42));
                draw_ellipse(fs_tx - fs_cap_w * 0.64, fs_cap_y - fs_cap_h * 0.88,
                    fs_tx + fs_cap_w * 0.64, fs_cap_y + fs_cap_h * 0.42, true);
                draw_set_alpha(fs_blast_alpha * 0.38);
                draw_set_color(make_color_rgb(91,76,69));
                draw_ellipse(fs_tx - fs_cap_w * 0.48, fs_cap_y - fs_cap_h * 1.18,
                    fs_tx + fs_cap_w * 0.48, fs_cap_y + fs_cap_h * 0.12, true);
                for (var fs_smoke = 0; fs_smoke < 13; fs_smoke++)
                {
                    var fs_sma = 186 + fs_smoke * 14.5;
                    var fs_smx = fs_tx + lengthdir_x(fs_cap_w * (0.45 + 0.18 * sin(fs_smoke * 1.7)), fs_sma);
                    var fs_smy = fs_cap_y - fs_cap_h * (0.38 + 0.32 * sin(fs_smoke * 2.1 + 1));
                    var fs_smr = fs_cap_h * (0.22 + (fs_smoke mod 4) * 0.045);
                    draw_set_alpha(fs_blast_alpha * 0.36);
                    draw_set_color(make_color_rgb(65,54,51));
                    draw_circle(fs_smx + 3, fs_smy + 5, fs_smr * 1.14, true);
                    draw_set_alpha(fs_blast_alpha * 0.32);
                    draw_set_color(make_color_rgb(127,104,89));
                    draw_circle(fs_smx, fs_smy, fs_smr, true);
                    draw_set_alpha(fs_blast_alpha * 0.20);
                    draw_set_color(make_color_rgb(173,143,112));
                    draw_ellipse(fs_smx - fs_smr * 0.68, fs_smy - fs_smr * 0.52,
                        fs_smx + fs_smr * 0.54, fs_smy - fs_smr * 0.05, true);
                }

                // 火柱由宽度不一的多股上升焰流组成，边缘不再是简单三角形。
                for (var fs_stem = 0; fs_stem < 9; fs_stem++)
                {
                    var fs_stem_side = (fs_stem - 4) * fs_cap_w * 0.075;
                    var fs_stem_bend = sin(fs_cloud_p * 4 + fs_stem * 1.3) * fs_cap_w * 0.035;
                    var fs_stem_w = fs_cap_w * (0.045 + 0.018 * (fs_stem mod 3));
                    draw_set_alpha(fs_blast_alpha * 0.68);
                    draw_set_color(fs_stem mod 2 == 0 ? make_color_rgb(174, 39, 17) : make_color_rgb(235, 79, 22));
                    draw_triangle(fs_tx + fs_stem_side - fs_stem_w, fs_ground_y,
                        fs_tx + fs_stem_side + fs_stem_w, fs_ground_y,
                        fs_tx + fs_stem_bend + fs_stem_side * 0.45, fs_cap_y + fs_cap_h * 0.20, false);
                }

                // 云帽多层实体叠合，轮廓由大小不一的翻卷焰团组成。
                draw_set_alpha(fs_blast_alpha * 0.78);
                draw_set_color(make_color_rgb(111, 30, 22));
                draw_ellipse(fs_tx - fs_cap_w * 1.02, fs_cap_y - fs_cap_h * 0.30,
                    fs_tx + fs_cap_w * 1.02, fs_cap_y + fs_cap_h * 0.58, true);
                draw_set_color(make_color_rgb(204, 62, 24));
                draw_ellipse(fs_tx - fs_cap_w * 0.80, fs_cap_y - fs_cap_h * 0.54,
                    fs_tx + fs_cap_w * 0.80, fs_cap_y + fs_cap_h * 0.38, true);
                draw_set_color(make_color_rgb(255, 143, 43));
                draw_ellipse(fs_tx - fs_cap_w * 0.55, fs_cap_y - fs_cap_h * 0.60,
                    fs_tx + fs_cap_w * 0.55, fs_cap_y + fs_cap_h * 0.25, true);
                draw_set_color(make_color_rgb(255, 220, 151));
                draw_ellipse(fs_tx - fs_cap_w * 0.28, fs_cap_y - fs_cap_h * 0.30,
                    fs_tx + fs_cap_w * 0.28, fs_cap_y + fs_cap_h * 0.12, true);

                for (var fs_roll = 0; fs_roll < 11; fs_roll++)
                {
                    var fs_roll_a = 180 + fs_roll * 18;
                    var fs_roll_x = fs_tx + lengthdir_x(fs_cap_w * 0.88, fs_roll_a);
                    var fs_roll_y = fs_cap_y + lengthdir_y(fs_cap_h * 0.34, fs_roll_a)
                        + sin(fs_roll * 1.7 + fs_cloud_p * 3) * fs_cap_h * 0.10;
                    var fs_roll_r = fs_cap_h * (0.16 + (fs_roll mod 4) * 0.045);
                    draw_set_alpha(fs_blast_alpha * 0.80);
                    draw_set_color(fs_roll mod 2 == 0 ? make_color_rgb(255, 174, 70) : make_color_rgb(180, 48, 23));
                    draw_circle(fs_roll_x, fs_roll_y, fs_roll_r, true);
                    draw_set_color(make_color_rgb(255, 225, 163));
                    draw_circle(fs_roll_x - fs_roll_r * 0.18, fs_roll_y - fs_roll_r * 0.18, fs_roll_r * 0.40, true);
                }


                // 云帽外沿的翻卷层：每个焰团都有暗部、主焰面和窄亮边，不再是一整块椭圆。
                for (var fs_lobe = 0; fs_lobe < 15; fs_lobe++)
                {
                    var fs_la = 188 + fs_lobe * 12.8;
                    var fs_lx = fs_tx + lengthdir_x(fs_cap_w * (0.72 + 0.16 * sin(fs_lobe * 2.4)), fs_la);
                    var fs_ly = fs_cap_y + lengthdir_y(fs_cap_h * 0.47, fs_la)
                        + sin(fs_lobe * 2.0 + fs_cloud_p * 4) * fs_cap_h * 0.10;
                    var fs_lr = fs_cap_h * (0.19 + (fs_lobe mod 4) * 0.035);
                    draw_set_alpha(fs_blast_alpha * 0.76);
                    draw_set_color(make_color_rgb(119,31,19));
                    draw_ellipse(fs_lx - fs_lr * 1.18, fs_ly - fs_lr * 0.55,
                        fs_lx + fs_lr * 1.18, fs_ly + fs_lr * 0.68, true);
                    draw_set_alpha(fs_blast_alpha * 0.82);
                    draw_set_color(fs_lobe mod 3 == 0 ? make_color_rgb(255,117,29) : make_color_rgb(224,72,22));
                    draw_ellipse(fs_lx - fs_lr, fs_ly - fs_lr * 0.62,
                        fs_lx + fs_lr, fs_ly + fs_lr * 0.48, true);
                    draw_set_alpha(fs_blast_alpha * 0.64);
                    draw_set_color(make_color_rgb(255,205,119));
                    draw_ellipse(fs_lx - fs_lr * 0.48, fs_ly - fs_lr * 0.46,
                        fs_lx + fs_lr * 0.52, fs_ly - fs_lr * 0.04, true);
                }

                // 云帽内部的弧形翻卷纹，表现高温气体向外翻滚而非静止的平面色块。
                for (var fs_fold = 0; fs_fold < 8; fs_fold++)
                {
                    var fs_fa = 198 + fs_fold * 21;
                    var fs_fx1 = fs_tx + lengthdir_x(fs_cap_w * 0.18, fs_fa);
                    var fs_fy1 = fs_cap_y + lengthdir_y(fs_cap_h * 0.16, fs_fa);
                    var fs_fx2 = fs_tx + lengthdir_x(fs_cap_w * (0.42 + 0.035 * (fs_fold mod 3)), fs_fa + 13);
                    var fs_fy2 = fs_cap_y + lengthdir_y(fs_cap_h * 0.38, fs_fa + 13);
                    var fs_fx3 = fs_tx + lengthdir_x(fs_cap_w * 0.69, fs_fa + 24);
                    var fs_fy3 = fs_cap_y + lengthdir_y(fs_cap_h * 0.22, fs_fa + 24);
                    draw_set_alpha(fs_blast_alpha * 0.62);
                    draw_set_color(make_color_rgb(255,220,157));
                    draw_line_width(fs_fx1, fs_fy1, fs_fx2, fs_fy2, 2.0);
                    draw_line_width(fs_fx2, fs_fy2, fs_fx3, fs_fy3, 1.2);
                    draw_set_alpha(fs_blast_alpha * 0.36);
                    draw_set_color(make_color_rgb(119,30,18));
                    draw_line_width(fs_fx1 + 2, fs_fy1 + 4, fs_fx3 + 3, fs_fy3 + 5, 3.0);
                }

                // 冲击波采用多道不完整的椭圆环，亮边与暗边错开，增强地面扩张的厚度。
                for (var fs_shock = 0; fs_shock < 4; fs_shock++)
                {
                    var fs_sr = fs_ring_r * (0.42 + fs_shock * 0.18);
                    draw_set_alpha(fs_blast_alpha * (0.42 - fs_shock * 0.065));
                    draw_set_color(fs_shock mod 2 == 0 ? make_color_rgb(255,230,174) : make_color_rgb(184,53,22));
                    draw_ellipse(fs_tx - fs_sr, fs_ground_y - fs_sr * 0.105 - fs_shock * 2,
                        fs_tx + fs_sr, fs_ground_y + fs_sr * 0.105 - fs_shock * 2, false);
                    draw_set_alpha(fs_blast_alpha * 0.30);
                    draw_set_color(make_color_rgb(255,143,49));
                    draw_ellipse(fs_tx - fs_sr * 0.86, fs_ground_y - fs_sr * 0.052 + 3,
                        fs_tx + fs_sr * 0.86, fs_ground_y + fs_sr * 0.052 + 3, false);
                }

                // 爆心向外抛出的不规则燃烧碎片：有长短不同的轨迹，不排成均匀放射线。
                for (var fs_shard = 0; fs_shard < 24; fs_shard++)
                {
                    var fs_sha = fs_shard * 47 + sin(fs_shard * 2.6) * 19;
                    var fs_shdist = fs_ring_r * (0.34 + 0.54 * ((fs_shard * 7) mod 11) / 10);
                    var fs_shx = fs_tx + lengthdir_x(fs_shdist, fs_sha);
                    var fs_shy = fs_ground_y + lengthdir_y(fs_shdist * 0.24, fs_sha) - fs_cloud_p * fs_h * (0.04 + (fs_shard mod 4) * 0.018);
                    var fs_shlen = 3 + (fs_shard mod 5) * 2;
                    draw_set_alpha(fs_blast_alpha * 0.58);
                    draw_set_color(fs_shard mod 4 == 0 ? c_white : make_color_rgb(255,126,36));
                    draw_line_width(fs_shx, fs_shy,
                        fs_shx + lengthdir_x(fs_shlen, fs_sha + 24),
                        fs_shy + lengthdir_y(fs_shlen, fs_sha + 24), 1.2 + (fs_shard mod 2));
                }

                // 火柱的纵向热流分层，明暗交替并略微偏转，避免单一三角柱的剪纸感。
                for (var fs_heat = 0; fs_heat < 7; fs_heat++)
                {
                    var fs_hx = fs_tx + (fs_heat - 3) * fs_cap_w * 0.095;
                    var fs_hy = lerp(fs_ground_y, fs_cap_y + fs_cap_h * 0.18, 0.22 + (fs_heat mod 4) * 0.17);
                    var fs_hw = fs_cap_w * (0.018 + (fs_heat mod 3) * 0.009);
                    draw_set_alpha(fs_blast_alpha * 0.48);
                    draw_set_color(fs_heat mod 2 == 0 ? make_color_rgb(255,190,87) : make_color_rgb(255,91,25));
                    draw_line_width(fs_hx, fs_hy, fs_hx + sin(fs_cloud_p * 5 + fs_heat) * fs_hw * 2,
                        fs_hy - fs_stem_h * 0.18, fs_hw);
                }


                // 火云内部的翻卷焰舌：从核心向云帽两翼弯折，形成不同长度的层叠火脊。
                for (var fs_tongue = 0; fs_tongue < 12; fs_tongue++)
                {
                    var fs_ta = 188 + fs_tongue * 15.2;
                    var fs_tbase = fs_cap_w * (0.18 + 0.035 * (fs_tongue mod 5));
                    var fs_tend = fs_cap_w * (0.48 + 0.035 * (fs_tongue mod 4));
                    var fs_t1x = fs_tx + lengthdir_x(fs_tbase, fs_ta);
                    var fs_t1y = fs_cap_y + fs_cap_h * (0.20 + (fs_tongue mod 3) * 0.10);
                    var fs_t2x = fs_tx + lengthdir_x(fs_tend, fs_ta + 12);
                    var fs_t2y = fs_cap_y + fs_cap_h * (0.04 + (fs_tongue mod 4) * 0.045);
                    var fs_t3x = fs_tx + lengthdir_x(fs_tend * 0.92, fs_ta + 25);
                    var fs_t3y = fs_cap_y - fs_cap_h * (0.10 + (fs_tongue mod 3) * 0.035);
                    draw_set_alpha(fs_blast_alpha * 0.62);
                    draw_set_color(make_color_rgb(142,34,18));
                    draw_triangle(fs_t1x - 4, fs_t1y + 5, fs_t1x + 5, fs_t1y + 4, fs_t3x, fs_t3y + 5, false);
                    draw_set_alpha(fs_blast_alpha * 0.72);
                    draw_set_color(fs_tongue mod 3 == 0 ? make_color_rgb(255,196,91) : make_color_rgb(255,112,30));
                    draw_triangle(fs_t1x - 2, fs_t1y, fs_t1x + 3, fs_t1y + 2, fs_t2x, fs_t2y, false);
                    draw_set_alpha(fs_blast_alpha * 0.46);
                    draw_set_color(make_color_rgb(255,230,171));
                    draw_line_width(fs_t1x, fs_t1y, fs_t2x, fs_t2y, 1.4);
                }

                // 烟柱与火柱交界处的热浪折射纹，表现向上卷吸的空气层。
                for (var fs_warp = 0; fs_warp < 9; fs_warp++)
                {
                    var fs_wy = lerp(fs_ground_y - fs_stem_h * 0.18, fs_cap_y + fs_cap_h * 0.30, fs_warp / 8);
                    var fs_ww = fs_cap_w * (0.20 + 0.035 * (fs_warp mod 4));
                    var fs_wx = fs_tx + sin(fs_cloud_p * 7 + fs_warp * 1.8) * fs_cap_w * 0.07;
                    draw_set_alpha(fs_blast_alpha * 0.26);
                    draw_set_color(make_color_rgb(255,198,115));
                    draw_line_width(fs_wx - fs_ww, fs_wy, fs_wx - fs_ww * 0.28, fs_wy - 3 - (fs_warp mod 3) * 2, 1.1);
                    draw_line_width(fs_wx + fs_ww * 0.24, fs_wy - 4, fs_wx + fs_ww, fs_wy + 1, 1.1);
                }

                // 地表爆心的放射状裂纹作为冲击视觉细节，不改变战斗地形。
                for (var fs_ground_crack = 0; fs_ground_crack < 17; fs_ground_crack++)
                {
                    var fs_ga = fs_ground_crack * 21.2 + sin(fs_ground_crack * 2.3) * 8;
                    var fs_glen = fs_ring_r * (0.24 + 0.18 * (fs_ground_crack mod 4));
                    var fs_gx1 = fs_tx + lengthdir_x(fs_ring_r * 0.08, fs_ga);
                    var fs_gy1 = fs_ground_y + lengthdir_y(fs_ring_r * 0.018, fs_ga);
                    var fs_gx2 = fs_tx + lengthdir_x(fs_glen * 0.62, fs_ga + 4);
                    var fs_gy2 = fs_ground_y + lengthdir_y(fs_glen * 0.045, fs_ga + 4);
                    var fs_gx3 = fs_tx + lengthdir_x(fs_glen, fs_ga - 5);
                    var fs_gy3 = fs_ground_y + lengthdir_y(fs_glen * 0.05, fs_ga - 5);
                    draw_set_alpha(fs_blast_alpha * 0.46);
                    draw_set_color(make_color_rgb(91,28,17));
                    draw_line_width(fs_gx1, fs_gy1 + 2, fs_gx2, fs_gy2 + 2, 2.4);
                    draw_line_width(fs_gx2, fs_gy2 + 2, fs_gx3, fs_gy3 + 2, 1.8);
                    draw_set_alpha(fs_blast_alpha * 0.54);
                    draw_set_color(make_color_rgb(255,178,75));
                    draw_line_width(fs_gx1, fs_gy1, fs_gx2, fs_gy2, 1.0);
                    draw_line_width(fs_gx2, fs_gy2, fs_gx3, fs_gy3, 0.8);
                }

                // 云帽下方的热浪和向外抛散的火星，给爆发补足尺度与纵深。
                for (var fs_ember = 0; fs_ember < 18; fs_ember++)
                {
                    var fs_ea = fs_ember * 20 + 7;
                    var fs_er = lerp(20, fs_ring_r * 0.82, fs_cloud_ease) * (0.55 + 0.45 * sin(fs_ember * 2.1));
                    var fs_ex = fs_tx + lengthdir_x(fs_er, fs_ea);
                    var fs_ey = fs_ground_y + lengthdir_y(fs_er * 0.20, fs_ea) - fs_cloud_p * fs_h * 0.12;
                    draw_set_alpha(fs_blast_alpha * 0.62);
                    draw_set_color(fs_ember mod 3 == 0 ? make_color_rgb(255, 230, 161) : make_color_rgb(255, 106, 29));
                    draw_circle(fs_ex, fs_ey, 1.5 + (fs_ember mod 3), true);
                }


                // 云帽顶部填充：用连续叠压的上升烟团补齐顶部轮廓，避免只剩两侧有云、中央顶部空洞。
                for (var fs_crown = 0; fs_crown < 17; fs_crown++)
                {
                    var fs_ua = 190 + fs_crown * 10.8;
                    var fs_ux = fs_tx + lengthdir_x(fs_cap_w * (0.60 + 0.11 * sin(fs_crown * 1.9)), fs_ua);
                    var fs_uy = fs_cap_y - fs_cap_h * (0.50 + 0.18 * sin(fs_crown * 2.4 + 0.7));
                    var fs_ur = fs_cap_h * (0.19 + (fs_crown mod 4) * 0.035);
                    draw_set_alpha(fs_blast_alpha * 0.56);
                    draw_set_color(make_color_rgb(82,45,35));
                    draw_circle(fs_ux + 2, fs_uy + 4, fs_ur * 1.12, true);
                    draw_set_alpha(fs_blast_alpha * 0.48);
                    draw_set_color(make_color_rgb(151,74,39));
                    draw_ellipse(fs_ux - fs_ur * 1.10, fs_uy - fs_ur * 0.78,
                        fs_ux + fs_ur * 1.10, fs_uy + fs_ur * 0.76, true);
                    draw_set_alpha(fs_blast_alpha * 0.34);
                    draw_set_color(make_color_rgb(211,119,57));
                    draw_ellipse(fs_ux - fs_ur * 0.70, fs_uy - fs_ur * 0.62,
                        fs_ux + fs_ur * 0.62, fs_uy - fs_ur * 0.04, true);
                }

                // 顶部中央的热焰穹顶：暗红底层、橙金主体和白金脊线连续覆盖烟云空隙。
                draw_set_alpha(fs_blast_alpha * 0.82);
                draw_set_color(make_color_rgb(132,35,20));
                draw_ellipse(fs_tx - fs_cap_w * 0.66, fs_cap_y - fs_cap_h * 1.02,
                    fs_tx + fs_cap_w * 0.66, fs_cap_y + fs_cap_h * 0.12, true);
                draw_set_alpha(fs_blast_alpha * 0.78);
                draw_set_color(make_color_rgb(231,77,23));
                draw_ellipse(fs_tx - fs_cap_w * 0.52, fs_cap_y - fs_cap_h * 0.96,
                    fs_tx + fs_cap_w * 0.52, fs_cap_y + fs_cap_h * 0.04, true);
                draw_set_alpha(fs_blast_alpha * 0.70);
                draw_set_color(make_color_rgb(255,151,48));
                draw_ellipse(fs_tx - fs_cap_w * 0.34, fs_cap_y - fs_cap_h * 0.86,
                    fs_tx + fs_cap_w * 0.34, fs_cap_y - fs_cap_h * 0.12, true);
                draw_set_alpha(fs_blast_alpha * 0.64);
                draw_set_color(make_color_rgb(255,220,142));
                draw_ellipse(fs_tx - fs_cap_w * 0.18, fs_cap_y - fs_cap_h * 0.72,
                    fs_tx + fs_cap_w * 0.18, fs_cap_y - fs_cap_h * 0.32, true);

                // 从云帽顶部抽出的数股火焰尖峰，打破平顶轮廓并填充上方负空间。
                for (var fs_peak = 0; fs_peak < 9; fs_peak++)
                {
                    var fs_px = fs_tx + (fs_peak - 4) * fs_cap_w * 0.105;
                    var fs_py = fs_cap_y - fs_cap_h * (0.76 + (fs_peak mod 4) * 0.12);
                    var fs_pw = fs_cap_w * (0.035 + (fs_peak mod 3) * 0.012);
                    draw_set_alpha(fs_blast_alpha * 0.72);
                    draw_set_color(fs_peak mod 2 == 0 ? make_color_rgb(188,43,18) : make_color_rgb(255,111,29));
                    draw_triangle(fs_px - fs_pw, fs_cap_y - fs_cap_h * 0.30,
                        fs_px + fs_pw, fs_cap_y - fs_cap_h * 0.30,
                        fs_px + sin(fs_peak * 1.7 + fs_cloud_p * 3) * fs_pw * 1.4,
                        fs_py, false);
                    draw_set_alpha(fs_blast_alpha * 0.58);
                    draw_set_color(make_color_rgb(255,214,132));
                    draw_line_width(fs_px, fs_cap_y - fs_cap_h * 0.42, fs_px, fs_py, 1.2);
                }

            }
        }
        break;

        case "forbidden_storm":
        {
            var fst_p = clamp(t, 0, 1);
            var fst_w = display_get_gui_width();
            var fst_h = display_get_gui_height();
            var fst_cx = fst_w * 0.52;
            var fst_cy = fst_h * 0.42;
            var fst_grow = clamp(fst_p / 0.60, 0, 1);
            draw_set_alpha(alpha * 0.42);
            draw_set_color(make_color_rgb(17, 31, 47));
            draw_rectangle(0, 0, fst_w, fst_h, false);

            // 四層不同高度的雲牆，彼此反向移動，覆蓋整個視野。
            for (var fst_cloud = 0; fst_cloud < 7; fst_cloud++)
            {
                var fst_y = -fst_h * 0.18 + fst_cloud * fst_h * 0.22;
                var fst_shift = sin(fst_p * 9 + fst_cloud * 1.4) * fst_w * 0.12;
                draw_set_alpha(alpha * (0.16 + (fst_cloud mod 3) * 0.07));
                draw_set_color(fst_cloud mod 2 == 0 ? make_color_rgb(33, 53, 73) : make_color_rgb(77, 105, 128));
                draw_rectangle(-fst_w * 0.15 + fst_shift, fst_y,
                    fst_w * 1.15 + fst_shift, fst_y + fst_h * 0.18, false);
                draw_set_alpha(alpha * 0.52);
                draw_set_color(make_color_rgb(166, 196, 211));
                draw_line_width(-fst_w * 0.12 + fst_shift, fst_y + fst_h * 0.16,
                    fst_w * 1.12 + fst_shift, fst_y + fst_h * 0.10, 3.5);
            }

            // 巨大氣旋的多層螺旋臂，從中心延伸到四角。
            for (var fst_arm = 0; fst_arm < 8; fst_arm++)
            {
                var fst_a = fst_arm * 45 + fst_p * 210;
                var fst_r0 = max(fst_w, fst_h) * 0.08;
                var fst_r1 = max(fst_w, fst_h) * (0.46 + 0.12 * sin(fst_p * 5 + fst_arm));
                var fst_x0 = fst_cx + lengthdir_x(fst_r0, fst_a);
                var fst_y0 = fst_cy + lengthdir_y(fst_r0 * 0.58, fst_a);
                var fst_x1 = fst_cx + lengthdir_x(fst_r1, fst_a + 68);
                var fst_y1 = fst_cy + lengthdir_y(fst_r1 * 0.58, fst_a + 68);
                draw_set_alpha(alpha * 0.58);
                draw_set_color(make_color_rgb(78, 124, 153));
                draw_line_width(fst_x0, fst_y0, fst_x1, fst_y1, 18 + fst_grow * 22);
                draw_set_alpha(alpha * 0.78);
                draw_set_color(make_color_rgb(190, 219, 231));
                draw_line_width(fst_x0, fst_y0, fst_x1, fst_y1, 2.6);
            }

            // 橫向風壓帶從一側掠過另一側，形成整屏尺度的速度感。
            for (var fst_gust = 0; fst_gust < 9; fst_gust++)
            {
                var fst_gy = fst_h * (0.08 + fst_gust * 0.105);
                var fst_offset = sin(fst_p * 11 + fst_gust) * 34;
                draw_set_alpha(alpha * 0.54);
                draw_set_color(make_color_rgb(128, 169, 190));
                draw_line_width(-40, fst_gy + fst_offset, fst_w + 40, fst_gy - 46 + fst_offset, 5 + (fst_gust mod 3) * 3);
            }
            draw_set_alpha(alpha * 0.58);
            draw_set_color(make_color_rgb(12, 24, 38));
            draw_ellipse(fst_cx - 130, fst_cy - 60, fst_cx + 130, fst_cy + 70, false);
        }
        break;

        // 寒灾：全屏风雪墙与冰雾吞没战场；主体由翻卷雪云、雪幕和冰脊构成，不使用长条线束。
        case "forbidden_blizzard":
        {
            var fb_p = clamp(t, 0, 1);
            var fb_w = display_get_gui_width();
            var fb_h = display_get_gui_height();
            var fb_sweep = fb_p * fb_w * 0.82;
            var fb_gust = sin(fb_p * 18) * 12;

            // 天空先被厚重的蓝灰风雪云层压暗，云团尺寸和高度不规则。
            draw_set_alpha(alpha * 0.34);
            draw_set_color(make_color_rgb(30, 53, 75));
            draw_rectangle(0, 0, fb_w, fb_h, false);
            for (var fb_cloud = 0; fb_cloud < 18; fb_cloud++)
            {
                var fb_cx = frac(fb_cloud * 0.173 + fb_p * 0.31) * (fb_w + 260) - 130;
                var fb_cy = fb_h * (0.06 + (fb_cloud mod 6) * 0.105)
                    + sin(fb_cloud * 2.4 + fb_p * 11) * 24;
                var fb_rx = fb_w * (0.055 + (fb_cloud mod 4) * 0.018);
                var fb_ry = fb_h * (0.045 + (fb_cloud mod 3) * 0.018);
                draw_set_alpha(alpha * (0.24 + (fb_cloud mod 3) * 0.055));
                draw_set_color(fb_cloud mod 2 == 0 ? make_color_rgb(54, 82, 108) : make_color_rgb(93, 124, 151));
                draw_ellipse(fb_cx - fb_rx, fb_cy - fb_ry, fb_cx + fb_rx, fb_cy + fb_ry, true);
                draw_set_alpha(alpha * 0.20);
                draw_set_color(make_color_rgb(174, 202, 221));
                draw_ellipse(fb_cx - fb_rx * 0.58, fb_cy - fb_ry * 0.58,
                    fb_cx + fb_rx * 0.42, fb_cy + fb_ry * 0.32, true);
            }

            // 三道不同深度的暴雪前沿：由重叠的巨大不规则雪团组成，整体斜向横扫。
            for (var fb_band = 0; fb_band < 3; fb_band++)
            {
                var fb_band_shift = fb_sweep * (0.55 + fb_band * 0.22);
                var fb_band_y = fb_h * (0.28 + fb_band * 0.22) + fb_gust * (fb_band + 1);
                var fb_count = 9 + fb_band * 2;
                for (var fb_mass = 0; fb_mass < fb_count; fb_mass++)
                {
                    var fb_mx = frac(fb_mass / fb_count + fb_band * 0.19 + fb_p * (0.52 + fb_band * 0.16))
                        * (fb_w + 360) - 180;
                    var fb_my = fb_band_y + sin(fb_mass * 1.8 + fb_p * 15) * (24 + fb_band * 13);
                    var fb_mw = fb_w * (0.075 + (fb_mass mod 4) * 0.018);
                    var fb_mh = fb_h * (0.055 + (fb_mass mod 3) * 0.025);
                    draw_set_alpha(alpha * (0.28 + fb_band * 0.08));
                    draw_set_color(fb_mass mod 2 == 0 ? make_color_rgb(103, 145, 177) : make_color_rgb(174, 204, 225));
                    draw_ellipse(fb_mx - fb_mw, fb_my - fb_mh,
                        fb_mx + fb_mw, fb_my + fb_mh, true);
                    draw_set_alpha(alpha * 0.34);
                    draw_set_color(make_color_rgb(224, 239, 248));
                    draw_ellipse(fb_mx - fb_mw * 0.62, fb_my - fb_mh * 0.48,
                        fb_mx + fb_mw * 0.42, fb_my + fb_mh * 0.38, true);
                }
            }

            // 雪幕以大片倾斜的层叠雪面掠过，不再画成几根横贯屏幕的长条。
            for (var fb_sheet = 0; fb_sheet < 7; fb_sheet++)
            {
                var fb_x = frac(fb_sheet * 0.213 + fb_p * (0.62 + fb_sheet * 0.025)) * (fb_w + 420) - 210;
                var fb_y = fb_h * (0.18 + fb_sheet * 0.105) + sin(fb_p * 14 + fb_sheet) * 20;
                var fb_span = fb_w * (0.18 + (fb_sheet mod 3) * 0.055);
                var fb_thick = fb_h * (0.035 + (fb_sheet mod 2) * 0.022);
                draw_set_alpha(alpha * 0.22);
                draw_set_color(make_color_rgb(188, 218, 237));
                draw_triangle(fb_x - fb_span, fb_y + fb_thick,
                    fb_x - fb_span * 0.22, fb_y - fb_thick * 0.55,
                    fb_x + fb_span, fb_y - fb_thick * 0.20, false);
                draw_set_alpha(alpha * 0.24);
                draw_set_color(make_color_rgb(235, 247, 255));
                draw_triangle(fb_x - fb_span * 0.65, fb_y + fb_thick * 0.35,
                    fb_x + fb_span * 0.10, fb_y - fb_thick * 0.28,
                    fb_x + fb_span * 0.82, fb_y - fb_thick * 0.05, false);
            }

            // 前景贴地霜雾与堆雪压住战场下缘，形成空间深度。
            draw_set_alpha(alpha * 0.30);
            draw_set_color(make_color_rgb(187, 218, 238));
            draw_ellipse(-fb_w * 0.12, fb_h * 0.68, fb_w * 0.62, fb_h * 1.12, true);
            draw_set_alpha(alpha * 0.34);
            draw_set_color(make_color_rgb(222, 239, 249));
            draw_ellipse(fb_w * 0.34, fb_h * 0.72, fb_w * 1.14, fb_h * 1.16, true);
            draw_set_alpha(alpha * 0.26);
            draw_set_color(make_color_rgb(115, 158, 188));
            draw_ellipse(fb_w * 0.12, fb_h * 0.84, fb_w * 0.88, fb_h * 1.10, true);

            // 近景冰脊从画面下方斜向拔起，大小错落、具有暗面与受光切面。
            var fb_ice_rise = clamp(fb_p / 0.72, 0, 1);
            for (var fb_ice = 0; fb_ice < 11; fb_ice++)
            {
                var fb_ix = fb_w * (fb_ice / 10) + sin(fb_ice * 2.1) * 22;
                var fb_ih = fb_h * (0.10 + (fb_ice mod 4) * 0.045) * fb_ice_rise;
                var fb_iw = fb_w * (0.018 + (fb_ice mod 3) * 0.009);
                draw_set_alpha(alpha * 0.52);
                draw_set_color(make_color_rgb(62, 105, 139));
                draw_triangle(fb_ix - fb_iw, fb_h + 12,
                    fb_ix + fb_iw * 0.12, fb_h - fb_ih,
                    fb_ix + fb_iw * 1.7, fb_h + 12, false);
                draw_set_alpha(alpha * 0.62);
                draw_set_color(make_color_rgb(173, 211, 236));
                draw_triangle(fb_ix - fb_iw, fb_h + 12,
                    fb_ix + fb_iw * 0.12, fb_h - fb_ih,
                    fb_ix - fb_iw * 0.10, fb_h - fb_ih * 0.30, false);
                draw_set_alpha(alpha * 0.52);
                draw_set_color(make_color_rgb(231, 246, 255));
                draw_line_width(fb_ix + fb_iw * 0.12, fb_h - fb_ih,
                    fb_ix - fb_iw * 0.10, fb_h - fb_ih * 0.30, 2.0);
            }

            // 雪花是小型晶片与不规则碎冰，而不是大量平行短线。
            for (var fb_flake = 0; fb_flake < 115; fb_flake++)
            {
                var fb_fx = frac(fb_flake * 0.137 + fb_p * (0.82 + (fb_flake mod 5) * 0.07)) * fb_w;
                var fb_fy = frac(fb_flake * 0.271 + fb_p * (0.58 + (fb_flake mod 7) * 0.045)) * fb_h;
                var fb_fr = 1.2 + (fb_flake mod 5) * 0.72;
                var fb_fa = fb_flake * 41 + fb_p * 230;
                draw_set_alpha(alpha * (0.34 + (fb_flake mod 4) * 0.12));
                draw_set_color(fb_flake mod 3 == 0 ? make_color_rgb(255, 255, 255) : make_color_rgb(185, 224, 247));
                draw_triangle(fb_fx, fb_fy - fb_fr,
                    fb_fx + fb_fr * 0.72, fb_fy + fb_fr * 0.35,
                    fb_fx - fb_fr * 0.72, fb_fy + fb_fr * 0.35, false);
                if (fb_flake mod 4 == 0)
                {
                    draw_set_alpha(alpha * 0.42);
                    draw_set_color(c_white);
                    draw_line_width(fb_fx - fb_fr * 1.2, fb_fy, fb_fx + fb_fr * 1.2, fb_fy, 1);
                    draw_line_width(fb_fx, fb_fy - fb_fr * 1.2, fb_fx, fb_fy + fb_fr * 1.2, 1);
                }
            }


            // 云层内部的涡旋褶皱：沿不同弧线叠加明暗云脊，避免椭圆团块显得像平面泡沫。
            for (var fb_vortex = 0; fb_vortex < 5; fb_vortex++)
            {
                var fb_vx = fb_w * (0.12 + fb_vortex * 0.19) + sin(fb_p * 5 + fb_vortex) * 38;
                var fb_vy = fb_h * (0.12 + (fb_vortex mod 3) * 0.13);
                var fb_vr = fb_w * (0.055 + (fb_vortex mod 2) * 0.022);
                for (var fb_fold = 0; fb_fold < 4; fb_fold++)
                {
                    var fb_fold_a = 198 + fb_fold * 19 + sin(fb_p * 8 + fb_vortex) * 7;
                    var fb_fold_x = fb_vx + lengthdir_x(fb_vr * (0.58 + fb_fold * 0.13), fb_fold_a);
                    var fb_fold_y = fb_vy + lengthdir_y(fb_h * (0.045 + fb_fold * 0.012), fb_fold_a);
                    draw_set_alpha(alpha * (0.18 + fb_fold * 0.035));
                    draw_set_color(fb_fold mod 2 == 0 ? make_color_rgb(37, 65, 91) : make_color_rgb(132, 165, 190));
                    draw_ellipse(fb_fold_x - fb_vr * 0.72, fb_fold_y - fb_h * 0.018,
                        fb_fold_x + fb_vr * 0.72, fb_fold_y + fb_h * 0.018, true);
                    draw_set_alpha(alpha * 0.22);
                    draw_set_color(make_color_rgb(203, 225, 239));
                    draw_ellipse(fb_fold_x - fb_vr * 0.34, fb_fold_y - fb_h * 0.008,
                        fb_fold_x + fb_vr * 0.34, fb_fold_y + fb_h * 0.008, true);
                }
            }

            // 雪暴前沿的碎裂雪檐：每团雪云边缘形成不规则冰雾凸起和阴影凹口。
            for (var fb_crest = 0; fb_crest < 34; fb_crest++)
            {
                var fb_cx2 = frac(fb_crest * 0.137 + fb_p * 0.57) * (fb_w + 220) - 110;
                var fb_cy2 = fb_h * (0.34 + (fb_crest mod 5) * 0.105)
                    + sin(fb_crest * 2.7 + fb_p * 13) * 18;
                var fb_cr = fb_h * (0.012 + (fb_crest mod 4) * 0.006);
                draw_set_alpha(alpha * 0.28);
                draw_set_color(make_color_rgb(218, 237, 248));
                draw_circle(fb_cx2, fb_cy2, fb_cr, true);
                draw_set_alpha(alpha * 0.20);
                draw_set_color(make_color_rgb(93, 130, 160));
                draw_circle(fb_cx2 + fb_cr * 0.42, fb_cy2 + fb_cr * 0.24, fb_cr * 0.54, true);
            }

            // 交错的风切雪屑：大小、方向、速度分层，不形成同向整齐线束。
            for (var fb_gust_particle = 0; fb_gust_particle < 52; fb_gust_particle++)
            {
                var fb_gpx = frac(fb_gust_particle * 0.193 + fb_p * (0.46 + (fb_gust_particle mod 6) * 0.09)) * fb_w;
                var fb_gpy = frac(fb_gust_particle * 0.317 + fb_p * (0.31 + (fb_gust_particle mod 4) * 0.08)) * fb_h;
                var fb_gpr = 2 + (fb_gust_particle mod 5) * 1.15;
                var fb_gpa = 18 + sin(fb_gust_particle * 1.9 + fb_p * 12) * 24;
                draw_set_alpha(alpha * (0.30 + (fb_gust_particle mod 3) * 0.13));
                draw_set_color(fb_gust_particle mod 4 == 0 ? make_color_rgb(255,255,255) : make_color_rgb(170,211,237));
                draw_triangle(fb_gpx + lengthdir_x(fb_gpr * 2.3, fb_gpa),
                    fb_gpy + lengthdir_y(fb_gpr * 2.3, fb_gpa),
                    fb_gpx + lengthdir_x(fb_gpr * 0.7, fb_gpa + 115),
                    fb_gpy + lengthdir_y(fb_gpr * 0.7, fb_gpa + 115),
                    fb_gpx + lengthdir_x(fb_gpr * 0.9, fb_gpa - 125),
                    fb_gpy + lengthdir_y(fb_gpr * 0.9, fb_gpa - 125), false);
            }

            // 冰脊表面增加层层叠压的冰片、纵向生长纹和横向断层。
            for (var fb_ice_detail = 0; fb_ice_detail < 11; fb_ice_detail++)
            {
                var fb_dix = fb_w * (fb_ice_detail / 10) + sin(fb_ice_detail * 2.1) * 22;
                var fb_dih = fb_h * (0.10 + (fb_ice_detail mod 4) * 0.045) * fb_ice_rise;
                var fb_diw = fb_w * (0.018 + (fb_ice_detail mod 3) * 0.009);
                for (var fb_layer = 0; fb_layer < 3; fb_layer++)
                {
                    var fb_lx = fb_dix + (fb_layer - 1) * fb_diw * 0.38;
                    var fb_ly = fb_h - fb_dih * (0.22 + fb_layer * 0.17);
                    draw_set_alpha(alpha * (0.24 + fb_layer * 0.08));
                    draw_set_color(fb_layer == 0 ? make_color_rgb(92,145,179) :
                        (fb_layer == 1 ? make_color_rgb(190,224,244) : make_color_rgb(235,248,255)));
                    draw_line_width(fb_lx, fb_h, fb_lx + sin(fb_ice_detail * 1.8 + fb_layer) * 5,
                        fb_ly, 1.0 + fb_layer * 0.45);
                }
                draw_set_alpha(alpha * 0.32);
                draw_set_color(make_color_rgb(220,241,253));
                draw_line_width(fb_dix - fb_diw * 0.45, fb_h - fb_dih * 0.54,
                    fb_dix + fb_diw * 0.22, fb_h - fb_dih * 0.63, 1.2);
            }

            // 地表积雪形成被风压推挤的波状雪垄，带有冷色背阴与亮白雪檐。
            for (var fb_drift = 0; fb_drift < 8; fb_drift++)
            {
                var fb_dx = fb_w * (fb_drift / 7) + sin(fb_drift * 2.2 + fb_p * 5) * 30;
                var fb_dy = fb_h * (0.87 + (fb_drift mod 3) * 0.035);
                var fb_dw = fb_w * (0.09 + (fb_drift mod 2) * 0.035);
                draw_set_alpha(alpha * 0.34);
                draw_set_color(make_color_rgb(116,157,185));
                draw_ellipse(fb_dx - fb_dw, fb_dy - fb_h * 0.045,
                    fb_dx + fb_dw, fb_dy + fb_h * 0.045, true);
                draw_set_alpha(alpha * 0.42);
                draw_set_color(make_color_rgb(226,241,250));
                draw_ellipse(fb_dx - fb_dw * 0.72, fb_dy - fb_h * 0.060,
                    fb_dx + fb_dw * 0.64, fb_dy + fb_h * 0.012, true);
            }

            // 风暴末段白雾压满画面，完成从原战场到寒灾地貌的视觉过渡。
            var fb_whiteout = clamp((fb_p - 0.78) / 0.22, 0, 1);
            draw_set_alpha(alpha * fb_whiteout * 0.18);
            draw_set_color(make_color_rgb(224, 241, 251));
            draw_rectangle(0, 0, fb_w, fb_h, false);
        }
        break;

        case "forbidden_mountain":
        {
            var fm_p = clamp(t, 0, 1);
            var fm_w = display_get_gui_width();
            var fm_h = display_get_gui_height();
            var fm_rise = clamp(fm_p / 0.70, 0, 1);
            draw_set_alpha(alpha * 0.24);
            draw_set_color(make_color_rgb(19, 22, 25));
            draw_rectangle(0, 0, fm_w, fm_h, false);

            // 远山先从天际线显现，轮廓铺满整个宽度。
            var fm_base = fm_h * (0.78 - fm_rise * 0.30);
            for (var fm_peak = 0; fm_peak < 9; fm_peak++)
            {
                var fm_px = fm_w * (fm_peak / 8);
                var fm_peak_h = fm_h * (0.20 + (fm_peak mod 4) * 0.075) * fm_rise;
                var fm_left = fm_px - fm_w * 0.14;
                var fm_right = fm_px + fm_w * 0.14;
                draw_set_alpha(alpha * 0.92);
                draw_set_color(fm_peak mod 2 == 0 ? make_color_rgb(57, 54, 49) : make_color_rgb(83, 76, 65));
                draw_triangle(fm_left, fm_base, fm_px, fm_base - fm_peak_h,
                    fm_right, fm_base, false);
                draw_set_color(make_color_rgb(145, 127, 98));
                draw_triangle(fm_left, fm_base, fm_px, fm_base - fm_peak_h,
                    fm_px - fm_w * 0.015, fm_base, false);
                draw_set_color(make_color_rgb(201, 183, 145));
                draw_line_width(fm_px, fm_base - fm_peak_h, fm_px - fm_w * 0.035, fm_base - fm_peak_h * 0.45, 2.2);
            }

            // 近景山脊从屏幕底端猛然抬升，遮住下方大部分战场。
            var fm_front = fm_h * (1.12 - fm_rise * 0.62);
            draw_set_alpha(alpha * 0.98);
            draw_set_color(make_color_rgb(43, 42, 39));
            draw_rectangle(0, fm_front, fm_w, fm_h, false);
            for (var fm_ridge = 0; fm_ridge < 7; fm_ridge++)
            {
                var fm_rx = fm_w * (fm_ridge / 6);
                var fm_rh = fm_h * (0.22 + (fm_ridge mod 3) * 0.10) * fm_rise;
                draw_set_color(fm_ridge mod 2 == 0 ? make_color_rgb(105, 92, 72) : make_color_rgb(75, 70, 61));
                draw_triangle(fm_rx - fm_w * 0.18, fm_front + 30,
                    fm_rx, fm_front - fm_rh,
                    fm_rx + fm_w * 0.18, fm_front + 30, false);
                draw_set_color(make_color_rgb(192, 170, 130));
                draw_line_width(fm_rx, fm_front - fm_rh, fm_rx - fm_w * 0.055, fm_front - fm_rh * 0.35, 3);
            }
            // 裂隙和崩落岩屑横跨画面，强调山体厚度。
            for (var fm_crack = 0; fm_crack < 12; fm_crack++)
            {
                var fm_cx = fm_w * (fm_crack / 11);
                draw_set_alpha(alpha * 0.58);
                draw_set_color(make_color_rgb(28, 27, 25));
                draw_line_width(fm_cx, fm_front + 15, fm_cx + 22, fm_front + 52 + (fm_crack mod 4) * 11, 2.5);
            }
        }
        break;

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
            // 千风所指：风不是实体三角刃，而是从低处持续向上拔升的风潮。
            // 六股主风柱从角色两侧与身后升起，越过头顶后散开，方向始终朝上。
            var thousand_p = clamp(t, 0, 1);
            var thousand_fade = clamp((thousand_p - 0.84) / 0.16, 0, 1);
            var thousand_live = 1 - thousand_fade;
            var thousand_cx = fx.tx;
            var thousand_cy = fx.ty - 18;
            var thousand_cols = [
                make_color_rgb(45, 137, 180), make_color_rgb(65, 181, 207),
                make_color_rgb(111, 218, 226), make_color_rgb(190, 243, 240),
                make_color_rgb(83, 169, 207), make_color_rgb(215, 250, 246)
            ];

            // 先有宽阔的上升气流：多段弧线从画面下方向上掠过头顶。
            for (var thousand_stream = 0; thousand_stream < 6; thousand_stream++)
            {
                var stream_side = thousand_stream - 2.5;
                var stream_base_x = thousand_cx + stream_side * 48;
                var stream_phase = thousand_p * 15 + thousand_stream * 1.7;
                var stream_prev_x = stream_base_x + sin(stream_phase) * 9;
                var stream_prev_y = thousand_cy + 154;
                for (var stream_seg = 1; stream_seg <= 13; stream_seg++)
                {
                    var stream_u = stream_seg / 13;
                    var stream_y = thousand_cy + 154 - stream_u * 330;
                    var stream_x = stream_base_x
                        + sin(stream_phase + stream_u * 3.8) * (12 + stream_u * 16)
                        + stream_u * stream_side * 13;
                    var stream_width = (13 - stream_u * 9) * (0.72 + 0.28 * sin(stream_u * pi));
                    draw_set_alpha(alpha * thousand_live * 0.19);
                    draw_set_color(thousand_cols[thousand_stream]);
                    draw_line_width(stream_prev_x, stream_prev_y, stream_x, stream_y,
                        stream_width * 2.8);
                    draw_set_alpha(alpha * thousand_live * 0.72);
                    draw_set_color(thousand_cols[thousand_stream]);
                    draw_line_width(stream_prev_x, stream_prev_y, stream_x, stream_y,
                        stream_width);
                    draw_set_alpha(alpha * thousand_live * 0.7);
                    draw_set_color(make_color_rgb(225, 251, 248));
                    draw_line_width(stream_prev_x - 2, stream_prev_y,
                        stream_x - 2, stream_y, max(1, stream_width * 0.16));
                    stream_prev_x = stream_x;
                    stream_prev_y = stream_y;
                }

                // 风柱两侧生出短羽状分流，像空气被高速拉伸，而非刀片或尖角符号。
                for (var stream_feather = 0; stream_feather < 4; stream_feather++)
                {
                    var feather_u = 0.22 + stream_feather * 0.18;
                    var feather_y = thousand_cy + 154 - feather_u * 330;
                    var feather_x = stream_base_x
                        + sin(stream_phase + feather_u * 3.8) * (12 + feather_u * 16)
                        + feather_u * stream_side * 13;
                    var feather_dir = (stream_side < 0) ? 28 : 152;
                    var feather_len = 18 + (stream_feather mod 2) * 10;
                    draw_set_alpha(alpha * thousand_live * 0.48);
                    draw_set_color(thousand_cols[(thousand_stream + 1) mod 6]);
                    draw_line_width(feather_x, feather_y,
                        feather_x + lengthdir_x(feather_len, feather_dir),
                        feather_y - feather_len * 0.72, 3.2);
                    draw_set_color(make_color_rgb(221, 250, 246));
                    draw_line_width(feather_x + 2, feather_y - 2,
                        feather_x + lengthdir_x(feather_len * 0.68, feather_dir),
                        feather_y - feather_len * 0.58, 1.1);
                }
            }

            // 六道上升风脊在头顶上方散开，明确表现“向上拔升”，而不是朝施法者回刺。
            for (var thousand_lift = 0; thousand_lift < 6; thousand_lift++)
            {
                var lift_side = thousand_lift - 2.5;
                var lift_x = thousand_cx + lift_side * 39;
                var lift_y = thousand_cy - 168;
                var lift_sway = sin(thousand_p * 12 + thousand_lift) * 9;
                draw_set_alpha(alpha * thousand_live * 0.7);
                draw_set_color(thousand_cols[thousand_lift]);
                draw_line_width(lift_x, lift_y + 28,
                    lift_x + lift_sway, lift_y - 12, 5.5);
                draw_set_color(make_color_rgb(239, 255, 250));
                draw_line_width(lift_x - 1, lift_y + 22,
                    lift_x + lift_sway - 1, lift_y - 9, 1.4);
                // 顶端是分散的气流尾梢，线条向上延续，不画封闭尖三角。
                draw_line_width(lift_x + lift_sway, lift_y - 12,
                    lift_x + lift_sway + lift_side * 7, lift_y - 31, 2.1);
            }

            // 细小风屑沿上升方向掠过，位置分散在角色两侧和头顶。
            for (var thousand_mote = 0; thousand_mote < 22; thousand_mote++)
            {
                var mote_u = frac(thousand_mote * 0.137 + thousand_p * 0.46);
                var mote_x = thousand_cx + (frac(thousand_mote * 0.319) - 0.5) * 250
                    + sin(thousand_p * 9 + thousand_mote) * 8;
                var mote_y = thousand_cy + 164 - mote_u * 350;
                draw_set_alpha(alpha * thousand_live * (0.3 + 0.5 * mote_u));
                draw_set_color((thousand_mote mod 4 == 0)
                    ? c_white : make_color_rgb(145, 225, 231));
                draw_line_width(mote_x, mote_y, mote_x + 2,
                    mote_y - 8 - (thousand_mote mod 3) * 3, 1.1 + (thousand_mote mod 2));
            }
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
            // 星火与燎原：星焰冠在头顶上方点燃，沿肩线向两侧展开。
            var surge_p = clamp(t, 0, 1);
            var surge_open = clamp(surge_p / 0.38, 0, 1);
            var surge_fade = 1 - clamp((surge_p - 0.82) / 0.18, 0, 1);
            var surge_x = fx.tx;
            var surge_y = fx.ty - 278;
            var surge_w = lerp(22, 116, surge_open);
            for (var surge_i = 0; surge_i < 5; surge_i++)
            {
                var surge_side = surge_i - 2;
                var surge_base_x = surge_x + surge_side * surge_w * 0.38;
                var surge_base_y = surge_y + 28 + abs(surge_side) * 5;
                var surge_tip_x = surge_base_x + surge_side * (12 + surge_open * 19);
                var surge_tip_y = surge_y - (48 + (2 - abs(surge_side)) * 23) * surge_open;
                var surge_mid_x = lerp(surge_base_x, surge_tip_x, 0.52)
                    + sin(surge_p * 17 + surge_i * 1.8) * 7;
                var surge_mid_y = lerp(surge_base_y, surge_tip_y, 0.52);
                draw_set_alpha(alpha * surge_fade * 0.72);
                draw_set_color(make_color_rgb(151, 43, 20));
                draw_triangle(surge_base_x - 12, surge_base_y, surge_base_x + 12,
                    surge_base_y, surge_tip_x, surge_tip_y, false);
                draw_set_color(make_color_rgb(246, 104, 34));
                draw_triangle(surge_base_x - 7, surge_base_y - 2, surge_mid_x,
                    surge_mid_y, surge_tip_x, surge_tip_y, false);
                draw_set_color(make_color_rgb(255, 211, 116));
                draw_line_width(surge_base_x, surge_base_y - 3, surge_mid_x,
                    surge_mid_y, 2);
                draw_line_width(surge_mid_x, surge_mid_y, surge_tip_x,
                    surge_tip_y + 5, 1.1);
            }
            // 两道焰流横向掠过肩线，强化上半身的视觉重心。
            for (var surge_side2 = -1; surge_side2 <= 1; surge_side2 += 2)
            {
                var surge_x1 = surge_x + surge_side2 * 12;
                var surge_x2 = surge_x + surge_side2 * (54 + surge_open * 84);
                var surge_yline = surge_y + 20 + sin(surge_p * 15 + surge_side2) * 4;
                draw_set_alpha(alpha * surge_fade * 0.62);
                draw_set_color(make_color_rgb(179, 53, 22));
                draw_line_width(surge_x1, surge_yline + 5, surge_x2,
                    surge_yline - 12, 8);
                draw_set_color(make_color_rgb(255, 147, 48));
                draw_line_width(surge_x1, surge_yline, surge_x2,
                    surge_yline - 15, 3);
                draw_set_color(make_color_rgb(255, 233, 171));
                draw_line_width(surge_x1 + surge_side2 * 8, surge_yline - 2,
                    surge_x2 - surge_side2 * 8, surge_yline - 16, 1);
            }
            // 菱形星核与短芒，不再用一圈圈小闪电。
            var surge_core = 10 + surge_open * 4 + sin(surge_p * 22) * 1.2;
            draw_set_alpha(alpha * surge_fade * 0.22);
            draw_set_color(make_color_rgb(255, 131, 40));
            draw_circle(surge_x, surge_y + 2, 30, false);
            draw_set_alpha(alpha * surge_fade * 0.95);
            draw_set_color(make_color_rgb(255, 174, 61));
            draw_triangle(surge_x, surge_y - surge_core * 1.7, surge_x - surge_core,
                surge_y, surge_x, surge_y + surge_core * 1.2, false);
            draw_set_color(make_color_rgb(255, 239, 184));
            draw_triangle(surge_x, surge_y - surge_core * 1.7, surge_x + surge_core,
                surge_y, surge_x, surge_y + surge_core * 1.2, false);
            draw_set_color(c_white);
            draw_circle(surge_x - 2, surge_y - 3, 3, false);
            for (var surge_spark = 0; surge_spark < 9; surge_spark++)
            {
                var spark_u = frac(surge_spark * 0.173 + surge_p * 0.31);
                var spark_x = surge_x + (spark_u - 0.5) * 170;
                var spark_y = surge_y - 24 - ((surge_p * 75 + surge_spark * 19) mod 68);
                draw_set_alpha(alpha * surge_fade * 0.7);
                draw_set_color((surge_spark mod 3 == 0) ? c_white : make_color_rgb(255, 190, 91));
                draw_line_width(spark_x, spark_y, spark_x + (spark_u - 0.5) * 7,
                    spark_y - 8, 1.4);
            }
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
            // 三枚微日合为一枚高悬日核，日冕从头顶上方爆开。
            var pr_p = clamp(t, 0, 1);
            var pr_form = clamp(pr_p / 0.24, 0, 1);
            var pr_bloom = clamp((pr_p - 0.18) / 0.48, 0, 1);
            var pr_fade = 1 - clamp((pr_p - 0.72) / 0.28, 0, 1);
            var pr_x = fx.tx;
            var pr_y = fx.ty - 258;
            var pr_r = lerp(7, 25, pr_form);
            // 三道细长熔金线汇向日核，完成后消散。
            if (pr_p < 0.30)
            {
                for (var pr_i = 0; pr_i < 3; pr_i++)
                {
                    var pr_side = pr_i - 1;
                    var pr_sx = pr_x + pr_side * 82;
                    var pr_sy = pr_y + 42 + abs(pr_side) * 17;
                    draw_set_alpha(alpha * (1 - pr_form) * 0.8);
                    draw_set_color(make_color_rgb(255, 126, 35));
                    draw_line_width(pr_sx, pr_sy, pr_x, pr_y, 5 - abs(pr_side));
                    draw_set_color(make_color_rgb(255, 232, 164));
                    draw_line_width(pr_sx, pr_sy, pr_x, pr_y, 1.3);
                }
            }
            // 日核具有暗背面、受光切面与偏心白热点。
            draw_set_alpha(alpha * pr_fade * 0.22);
            draw_set_color(make_color_rgb(255, 105, 25));
            draw_circle(pr_x, pr_y, pr_r * 2.2, false);
            draw_set_alpha(alpha * pr_fade * 0.96);
            draw_set_color(make_color_rgb(145, 34, 12));
            draw_circle(pr_x, pr_y + 3, pr_r, false);
            draw_set_color(make_color_rgb(225, 76, 18));
            draw_triangle(pr_x, pr_y - pr_r, pr_x - pr_r, pr_y + 2,
                pr_x + pr_r * 0.12, pr_y + pr_r, false);
            draw_set_color(make_color_rgb(255, 163, 43));
            draw_triangle(pr_x, pr_y - pr_r, pr_x + pr_r, pr_y + 2,
                pr_x + pr_r * 0.12, pr_y + pr_r, false);
            draw_set_color(make_color_rgb(255, 230, 148));
            draw_ellipse(pr_x - pr_r * 0.55, pr_y - pr_r * 0.62,
                pr_x + pr_r * 0.2, pr_y - pr_r * 0.05, false);
            draw_set_color(c_white);
            draw_circle(pr_x - pr_r * 0.25, pr_y - pr_r * 0.34, 2.8, false);
            // 八片长短不一的日冕焰刃向外翻卷，避免三颗球并排的观感。
            for (var pr_flame = 0; pr_flame < 8; pr_flame++)
            {
                var pr_a = pr_flame * 45 + 8;
                var pr_len = (22 + (pr_flame mod 3) * 12) * pr_bloom;
                var pr_bx = pr_x + lengthdir_x(pr_r * 0.72, pr_a);
                var pr_by = pr_y + lengthdir_y(pr_r * 0.72, pr_a);
                var pr_tx = pr_x + lengthdir_x(pr_r + pr_len,
                    pr_a + sin(pr_p * 13 + pr_flame) * 8);
                var pr_ty = pr_y + lengthdir_y(pr_r + pr_len,
                    pr_a + sin(pr_p * 13 + pr_flame) * 8);
                var pr_mx = lerp(pr_bx, pr_tx, 0.55) + lengthdir_x(7, pr_a + 90);
                var pr_my = lerp(pr_by, pr_ty, 0.55) + lengthdir_y(7, pr_a + 90);
                draw_set_alpha(alpha * pr_fade * 0.76);
                draw_set_color(make_color_rgb(156, 38, 13));
                draw_triangle(pr_bx - 5, pr_by, pr_bx + 5, pr_by, pr_tx, pr_ty, false);
                draw_set_color(make_color_rgb(255, 117, 27));
                draw_triangle(pr_bx, pr_by, pr_mx, pr_my, pr_tx, pr_ty, false);
                draw_set_color(make_color_rgb(255, 218, 111));
                draw_line_width(pr_bx, pr_by, pr_mx, pr_my, 2);
            }
            // 爆发的日芒斜向上方劈开，避免能量压在角色裙摆位置。
            if (pr_p > 0.20 && pr_p < 0.84)
            {
                for (var pr_beam = 0; pr_beam < 5; pr_beam++)
                {
                    var pr_a2 = 220 + pr_beam * 25;
                    var pr_len2 = 34 + pr_bloom * 82;
                    var pr_ex = pr_x + lengthdir_x(pr_len2, pr_a2);
                    var pr_ey = pr_y + lengthdir_y(pr_len2, pr_a2);
                    draw_set_alpha(alpha * pr_fade * 0.48);
                    draw_set_color(make_color_rgb(255, 127, 34));
                    draw_line_width(pr_x, pr_y, pr_ex, pr_ey, 6 - (pr_beam mod 2));
                    draw_set_color(make_color_rgb(255, 239, 181));
                    draw_line_width(pr_x, pr_y, pr_ex, pr_ey, 1.2);
                }
            }
            // 余烬全部向上飘散，最后自然淡出。
            for (var pr_e = 0; pr_e < 13; pr_e++)
            {
                var pr_u = frac(pr_e * 0.137 + pr_p * 0.29);
                var pr_ex2 = pr_x + (pr_u - 0.5) * 190;
                var pr_ey2 = pr_y - 24 - ((pr_p * 96 + pr_e * 17) mod 112);
                draw_set_alpha(alpha * pr_fade * 0.7);
                draw_set_color((pr_e mod 4 == 0) ? c_white : make_color_rgb(255, 180, 73));
                draw_circle(pr_ex2, pr_ey2, 1.2 + (pr_e mod 3) * 0.6, false);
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
            // 风墙：不是九根并排风柱，而是一整面被气流托起、鼓动并向两侧翻卷的风幕。
            var wall_p = clamp(t, 0, 1);
            var wall_rise = clamp(wall_p / 0.34, 0, 1);
            var wall_fade = clamp((wall_p - 0.76) / 0.24, 0, 1);
            var wall_cols = [make_color_rgb(55, 155, 205), make_color_rgb(105, 220, 235),
                make_color_rgb(185, 245, 240), make_color_rgb(105, 175, 225)];
            var wall_cx = fx.tx;
            var wall_base = fx.ty + 34;

            // 先铺出连续的半透明风幕：横向宽面有不同鼓包，边缘不齐。
            for (var wall_sheet = 0; wall_sheet < 4; wall_sheet++)
            {
                var wall_prev_sx = 0;
                var wall_prev_sy = 0;
                for (var wall_seg = 0; wall_seg <= 44; wall_seg++)
                {
                    var wall_u = wall_seg / 44;
                    var wall_x = wall_cx - 112 + wall_u * 224;
                    var wall_wave = sin(wall_u * pi * 3.1 + wall_p * 8 + wall_sheet * 0.82);
                    var wall_lobe = sin(wall_u * pi * 2.0 - wall_p * 5 + wall_sheet * 1.3);
                    var wall_top = wall_base - (74 + wall_sheet * 13) * wall_rise
                        - wall_wave * (9 + wall_sheet * 2) - wall_lobe * 7;
                    var wall_bottom = wall_base - wall_sheet * 8
                        + sin(wall_u * pi * 2 + wall_p * 6 + wall_sheet) * 5;
                    var wall_y = lerp(wall_bottom, wall_top, 0.5)
                        + sin(wall_u * pi * 2.4 + wall_p * 7 + wall_sheet * 0.9) * 8;
                    if (wall_seg > 0)
                    {
                        var wall_edge = sin(wall_u * pi);
                        draw_set_alpha(alpha * (1 - wall_fade) * (0.12 + wall_edge * 0.12));
                        draw_set_color(wall_cols[wall_sheet mod 4]);
                        draw_line_width(wall_prev_sx, wall_prev_sy, wall_x, wall_y,
                            10 + wall_edge * (18 - wall_sheet * 2));
                        draw_set_alpha(alpha * (1 - wall_fade) * (0.2 + wall_edge * 0.18));
                        draw_set_color(wall_sheet mod 2 == 0
                            ? make_color_rgb(159, 231, 232) : make_color_rgb(71, 165, 197));
                        draw_line_width(wall_prev_sx, wall_prev_sy - 2,
                            wall_x, wall_y - 2, 2.0 + wall_edge * 2.2);
                    }
                    wall_prev_sx = wall_x;
                    wall_prev_sy = wall_y;
                }
            }

            // 多股主风脊从地面拔起后彼此交叠，路径有S形弯曲而非垂直直线。
            for (var wall_i = 0; wall_i < 7; wall_i++)
            {
                var wall_u = wall_i / 6;
                var wall_prev_x = 0;
                var wall_prev_y = 0;
                var wall_height = (62 + (wall_i mod 4) * 16) * wall_rise;
                for (var wall_j = 0; wall_j <= 28; wall_j++)
                {
                    var wall_v = wall_j / 28;
                    var wall_x = wall_cx - 92 + wall_u * 184
                        + sin(wall_v * pi * 1.55 + wall_p * 8 + wall_i * 1.17) * (8 + wall_v * 13)
                        + sin(wall_v * pi * 2.2 + wall_i) * 4;
                    var wall_y = wall_base - wall_v * wall_height
                        + sin(wall_v * pi * 2 + wall_p * 6 + wall_i * 0.8) * 5;
                    if (wall_j > 0)
                    {
                        var wall_taper = sin(wall_v * pi * 0.86);
                        draw_set_alpha(alpha * (1 - wall_fade) * (0.26 + wall_taper * 0.24));
                        draw_set_color(wall_cols[wall_i mod 4]);
                        draw_line_width(wall_prev_x, wall_prev_y, wall_x, wall_y,
                            2.2 + wall_taper * (6 + (wall_i mod 3) * 2));
                        draw_set_alpha(alpha * (1 - wall_fade) * (0.52 + wall_taper * 0.22));
                        draw_set_color(make_color_rgb(203, 244, 240));
                        draw_line_width(wall_prev_x - 1.1, wall_prev_y,
                            wall_x - 1.1, wall_y, 0.8 + wall_taper * 1.1);
                    }
                    wall_prev_x = wall_x;
                    wall_prev_y = wall_y;
                }
            }

            // 顶缘的风浪向左右翻开，形成高低错落的浪冠。
            for (var wall_crest = 0; wall_crest < 5; wall_crest++)
            {
                var wall_side = wall_crest mod 2 == 0 ? -1 : 1;
                var wall_origin_x = wall_cx + wall_side * (22 + wall_crest * 13);
                var wall_origin_y = wall_base - (74 + (wall_crest mod 3) * 13) * wall_rise;
                var wall_prev_cx = wall_origin_x;
                var wall_prev_cy = wall_origin_y;
                for (var wall_cs = 1; wall_cs <= 18; wall_cs++)
                {
                    var wall_u = wall_cs / 18;
                    var wall_cx2 = wall_origin_x + wall_side * wall_u * (28 + wall_crest * 5);
                    var wall_cy2 = wall_origin_y - sin(wall_u * pi) * (15 + (wall_crest mod 2) * 8)
                        + wall_u * 12 + sin(wall_u * pi * 2 + wall_p * 9) * 3;
                    draw_set_alpha(alpha * (1 - wall_fade) * 0.42 * sin(wall_u * pi * 0.85));
                    draw_set_color(wall_crest mod 2 == 0
                        ? make_color_rgb(121, 218, 226) : make_color_rgb(61, 157, 193));
                    draw_line_width(wall_prev_cx, wall_prev_cy, wall_cx2, wall_cy2,
                        4.2 - wall_u * 2.1);
                    draw_set_alpha(alpha * (1 - wall_fade) * 0.68 * sin(wall_u * pi * 0.85));
                    draw_set_color(make_color_rgb(220, 249, 242));
                    draw_line_width(wall_prev_cx - 1, wall_prev_cy - 1,
                        wall_cx2 - 1, wall_cy2 - 1, 0.9);
                    wall_prev_cx = wall_cx2;
                    wall_prev_cy = wall_cy2;
                }
            }

            // 少量横向风丝穿过风幕表面，位置随时间错动，不排列成等距粒子墙。
            for (var wall_k = 0; wall_k < 10; wall_k++)
            {
                var wall_y = wall_base - 22 - (wall_k mod 4) * 21
                    + sin(t * 13 + wall_k * 1.7) * 7;
                var wall_x = wall_cx - 108 + ((t * 83 + wall_k * 43) mod 216);
                var wall_len = 8 + (wall_k mod 3) * 5;
                draw_set_alpha(alpha * (1 - wall_fade) * (0.26 + (wall_k mod 3) * 0.12));
                draw_set_color(wall_k mod 4 == 0 ? c_white : wall_cols[wall_k mod 4]);
                draw_line_width(wall_x, wall_y, wall_x + wall_len,
                    wall_y - 2 - sin(t * 8 + wall_k) * 3, 1.0 + (wall_k mod 2) * 0.5);
            }
        }
        break;

        case "lava_ward":
        {
            // 熔岩加护：玄黑火山岩甲以不规则晶面悬浮在周身，裂隙深处透出流动熔光。
            var lava_p = clamp(t, 0, 1);
            var lava_fade = clamp((lava_p - 0.78) / 0.22, 0, 1);
            var lava_cols = [make_color_rgb(65, 48, 48), make_color_rgb(105, 58, 43),
                make_color_rgb(130, 72, 48), make_color_rgb(78, 61, 58)];

            // 八块岩甲错开高度与朝向，不再使用扁平椭圆轮廓。
            for (var lava_i = 0; lava_i < 8; lava_i++)
            {
                var lava_a = lava_i * 45 + 18 + sin(t * 8 + lava_i) * 4;
                var lava_x = fx.tx + lengthdir_x(78 + (lava_i mod 3) * 7, lava_a);
                var lava_y = fx.ty - 8 + lengthdir_y(68 + (lava_i mod 2) * 9, lava_a);
                var lava_w = 13 + (lava_i mod 3) * 4;
                var lava_h = 16 + (lava_i mod 4) * 4;
                var lava_breathe = 0.72 + 0.28 * sin(t * 12 + lava_i * 1.7);
                var lava_sway = sin(t * 5 + lava_i * 2.2) * 2;

                var lava_top_x = lava_x + lava_sway;
                var lava_top_y = lava_y - lava_h;
                var lava_ul_x = lava_x - lava_w * 0.62;
                var lava_ul_y = lava_y - lava_h * 0.56;
                var lava_left_x = lava_x - lava_w;
                var lava_left_y = lava_y - 1;
                var lava_ll_x = lava_x - lava_w * 0.56;
                var lava_ll_y = lava_y + lava_h * 0.66;
                var lava_bottom_x = lava_x + lava_w * 0.22;
                var lava_bottom_y = lava_y + lava_h;
                var lava_right_x = lava_x + lava_w;
                var lava_right_y = lava_y - lava_h * 0.08;
                var lava_ur_x = lava_x + lava_w * 0.58;
                var lava_ur_y = lava_y - lava_h * 0.68;

                // 岩甲外侧的暗投影与厚重背面。
                draw_set_alpha(alpha * (1 - lava_fade) * 0.72);
                draw_set_color(make_color_rgb(24, 23, 27));
                draw_triangle(lava_top_x + 3, lava_top_y + 4, lava_left_x + 3, lava_left_y + 4,
                    lava_bottom_x + 3, lava_bottom_y + 4, false);
                draw_triangle(lava_top_x + 3, lava_top_y + 4, lava_bottom_x + 3, lava_bottom_y + 4,
                    lava_right_x + 3, lava_right_y + 4, false);

                // 主体由不同明度的火山岩切面拼成，中心偏移制造不规则厚度。
                var lava_mid_x = lava_x - lava_w * 0.12;
                var lava_mid_y = lava_y - lava_h * 0.04;
                draw_set_alpha(alpha * (1 - lava_fade) * 0.94);
                draw_set_color(lava_cols[lava_i mod 4]);
                draw_triangle(lava_top_x, lava_top_y, lava_ul_x, lava_ul_y,
                    lava_mid_x, lava_mid_y, false);
                draw_triangle(lava_top_x, lava_top_y, lava_mid_x, lava_mid_y,
                    lava_ur_x, lava_ur_y, false);
                draw_set_color(make_color_rgb(48, 39, 39));
                draw_triangle(lava_ul_x, lava_ul_y, lava_left_x, lava_left_y,
                    lava_mid_x, lava_mid_y, false);
                draw_set_color(make_color_rgb(87, 55, 43));
                draw_triangle(lava_left_x, lava_left_y, lava_ll_x, lava_ll_y,
                    lava_mid_x, lava_mid_y, false);
                draw_set_color(make_color_rgb(58, 43, 41));
                draw_triangle(lava_ll_x, lava_ll_y, lava_bottom_x, lava_bottom_y,
                    lava_mid_x, lava_mid_y, false);
                draw_set_color(make_color_rgb(119, 65, 43));
                draw_triangle(lava_mid_x, lava_mid_y, lava_bottom_x, lava_bottom_y,
                    lava_right_x, lava_right_y, false);
                draw_set_color(make_color_rgb(75, 51, 45));
                draw_triangle(lava_mid_x, lava_mid_y, lava_right_x, lava_right_y,
                    lava_ur_x, lava_ur_y, false);

                // 外缘只强调受光的几段岩脊，避免画成完整描边图标。
                draw_set_alpha(alpha * (1 - lava_fade) * 0.82);
                draw_set_color(make_color_rgb(157, 104, 72));
                draw_line_width(lava_top_x, lava_top_y, lava_ul_x, lava_ul_y, 1.5);
                draw_line_width(lava_top_x, lava_top_y, lava_ur_x, lava_ur_y, 1.2);
                draw_line_width(lava_ul_x, lava_ul_y, lava_left_x, lava_left_y, 1.1);
                draw_line_width(lava_bottom_x, lava_bottom_y, lava_right_x, lava_right_y, 1.0);

                // 熔裂从岩甲内部岔开：先有暗色裂槽，再有细亮熔芯。
                var lava_crack_x = lava_x + sin(lava_i * 17) * lava_w * 0.22;
                var lava_crack_y = lava_y - lava_h * 0.58;
                var lava_branch_x = lava_x - lava_w * 0.46;
                var lava_branch_y = lava_y + lava_h * 0.12;
                var lava_end_x = lava_x + lava_w * 0.38;
                var lava_end_y = lava_y + lava_h * 0.62;
                draw_set_alpha(alpha * (1 - lava_fade) * 0.92);
                draw_set_color(make_color_rgb(35, 24, 24));
                draw_line_width(lava_crack_x, lava_crack_y, lava_x - 2, lava_y - 1, 4.6);
                draw_line_width(lava_x - 2, lava_y - 1, lava_end_x, lava_end_y, 3.8);
                draw_line_width(lava_x - 2, lava_y - 1, lava_branch_x, lava_branch_y, 2.8);
                draw_set_alpha(alpha * (1 - lava_fade) * lava_breathe);
                draw_set_color(make_color_rgb(230, 91 + (lava_i mod 3) * 24, 35));
                draw_line_width(lava_crack_x, lava_crack_y, lava_x - 2, lava_y - 1, 2.2);
                draw_line_width(lava_x - 2, lava_y - 1, lava_end_x, lava_end_y, 1.9);
                draw_line_width(lava_x - 2, lava_y - 1, lava_branch_x, lava_branch_y, 1.4);
                draw_set_color(make_color_rgb(255, 205, 112));
                draw_line_width(lava_crack_x + 0.5, lava_crack_y + 1,
                    lava_x - 2, lava_y - 1, 0.85);
                draw_line_width(lava_x - 2, lava_y - 1, lava_end_x - 1, lava_end_y - 1, 0.7);

                // 熔光在裂隙交汇处形成微小热核，而不是均匀圆点。
                draw_set_alpha(alpha * (1 - lava_fade) * lava_breathe * 0.72);
                draw_set_color(make_color_rgb(255, 177, 72));
                draw_circle(lava_x - 2, lava_y - 1, 2.1 + (lava_i mod 2), false);
            }

            // 岩甲间偶尔迸出短促熔屑，方向各异，强调岩片之间的空间距离。
            for (var lava_j = 0; lava_j < 11; lava_j++)
            {
                var lava_a2 = lava_j * 32.7 + t * 38;
                var lava_r2 = 79 + (lava_j mod 3) * 7;
                var lava_sx = fx.tx + lengthdir_x(lava_r2, lava_a2);
                var lava_sy = fx.ty - 3 + lengthdir_y(lava_r2 * 0.72, lava_a2);
                var lava_len = 4 + (lava_j mod 3) * 2;
                draw_set_alpha(alpha * (1 - lava_fade) * 0.58);
                draw_set_color(lava_j mod 4 == 0 ? make_color_rgb(255, 210, 125) : make_color_rgb(225, 105, 48));
                draw_line_width(lava_sx, lava_sy, lava_sx + lengthdir_x(lava_len, lava_a2 + 38),
                    lava_sy + lengthdir_y(lava_len, lava_a2 + 38), 1.3 + (lava_j mod 2) * 0.5);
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
            // 狂风·凝盾：多层气流在角色身前压成一面弧形风障。
            // 以纵向风幕、横向承压纹和两侧卷边表现盾面厚度，不使用圆环或球形光罩。
            var shield_p = clamp(t, 0, 1);
            var shield_fade = clamp((shield_p - 0.78) / 0.22, 0, 1);
            var shield_open = shield_p < 0.22 ? shield_p / 0.22 : 1;
            var shield_cx = fx.tx;
            var shield_cy = fx.ty - 20;
            var shield_w = 132 * shield_open;
            var shield_h = 158 * shield_open;
            var shield_drift = sin(shield_p * 10) * 5;

            // 盾面先形成一层低亮度的连续气压幕，中心略向外鼓起。
            for (var shield_band = 0; shield_band < 9; shield_band++)
            {
                var shield_u = shield_band / 8;
                var shield_xoff = (shield_u - 0.5) * 2;
                var shield_prev_x = 0;
                var shield_prev_y = 0;
                for (var shield_seg = 0; shield_seg <= 24; shield_seg++)
                {
                    var shield_v = shield_seg / 24;
                    var shield_y = shield_cy - shield_h * 0.5 + shield_v * shield_h;
                    var shield_bow = (1 - shield_xoff * shield_xoff) * 13;
                    var shield_x = shield_cx + shield_xoff * shield_w
                        + shield_bow + sin(shield_v * pi * 2 + shield_p * 7 + shield_band * 0.42) * 3;
                    if (shield_seg > 0)
                    {
                        var shield_edge = 1 - abs(shield_xoff) * 0.52;
                        draw_set_alpha(alpha * (1 - shield_fade) * 0.19 * shield_edge);
                        draw_set_color(make_color_rgb(39, 128, 159));
                        draw_line_width(shield_prev_x, shield_prev_y, shield_x, shield_y,
                            5 + (1 - abs(shield_xoff)) * 5);
                        draw_set_alpha(alpha * (1 - shield_fade) * 0.34 * shield_edge);
                        draw_set_color(make_color_rgb(105, 207, 218));
                        draw_line_width(shield_prev_x - 1, shield_prev_y,
                            shield_x - 1, shield_y, 1.0 + (1 - abs(shield_xoff)) * 1.4);
                    }
                    shield_prev_x = shield_x;
                    shield_prev_y = shield_y;
                }
            }

            // 盾面上的五道主风脊具有不同弯曲方向，像被压实的气流层彼此叠合。
            for (var shield_ridge = 0; shield_ridge < 5; shield_ridge++)
            {
                var shield_rx0 = shield_cx - shield_w * 0.46 + shield_ridge * shield_w * 0.23;
                var shield_prev_rx = 0;
                var shield_prev_ry = 0;
                for (var shield_rs = 0; shield_rs <= 30; shield_rs++)
                {
                    var shield_ru = shield_rs / 30;
                    var shield_ry = shield_cy - shield_h * 0.48 + shield_ru * shield_h * 0.96;
                    var shield_curve = sin(shield_ru * pi) * (shield_ridge - 2) * 5;
                    var shield_rx = shield_rx0 + shield_curve
                        + sin(shield_ru * pi * 2 + shield_p * 8 + shield_ridge) * 3;
                    if (shield_rs > 0)
                    {
                        draw_set_alpha(alpha * (1 - shield_fade) * 0.62);
                        draw_set_color(shield_ridge mod 2 == 0
                            ? make_color_rgb(63, 160, 190) : make_color_rgb(91, 196, 207));
                        draw_line_width(shield_prev_rx, shield_prev_ry, shield_rx, shield_ry,
                            2.4 + (shield_ridge == 2 ? 2.0 : 0));
                        draw_set_alpha(alpha * (1 - shield_fade) * 0.78);
                        draw_set_color(make_color_rgb(205, 245, 242));
                        draw_line_width(shield_prev_rx - 1.2, shield_prev_ry,
                            shield_rx - 1.2, shield_ry, 0.8);
                    }
                    shield_prev_rx = shield_rx;
                    shield_prev_ry = shield_ry;
                }
            }

            // 三道横向压力纹横贯盾面，中心受压处更亮，边缘逐渐消散。
            for (var shield_cross = 0; shield_cross < 3; shield_cross++)
            {
                var shield_vc = 0.24 + shield_cross * 0.26;
                var shield_prev_cx = 0;
                var shield_prev_cy = 0;
                for (var shield_cs = 0; shield_cs <= 32; shield_cs++)
                {
                    var shield_cu = shield_cs / 32;
                    var shield_xc = shield_cx - shield_w * 0.49 + shield_cu * shield_w * 0.98;
                    var shield_yc = shield_cy - shield_h * 0.5 + shield_vc * shield_h
                        + sin(shield_cu * pi) * (shield_cross - 1) * 7
                        + sin(shield_cu * pi * 2 + shield_p * 5) * 2;
                    if (shield_cs > 0)
                    {
                        var shield_ca = sin(shield_cu * pi);
                        draw_set_alpha(alpha * (1 - shield_fade) * shield_ca * 0.48);
                        draw_set_color(make_color_rgb(75, 173, 196));
                        draw_line_width(shield_prev_cx, shield_prev_cy, shield_xc, shield_yc, 2.8);
                        draw_set_alpha(alpha * (1 - shield_fade) * shield_ca * 0.8);
                        draw_set_color(make_color_rgb(216, 247, 241));
                        draw_line_width(shield_prev_cx, shield_prev_cy - 1,
                            shield_xc, shield_yc - 1, 0.85);
                    }
                    shield_prev_cx = shield_xc;
                    shield_prev_cy = shield_yc;
                }
            }

            // 两侧风幕向外翻卷，边缘有前后错开的厚度和回折。
            for (var shield_side = 0; shield_side < 2; shield_side++)
            {
                var shield_sign = shield_side == 0 ? -1 : 1;
                for (var shield_edge_line = 0; shield_edge_line < 3; shield_edge_line++)
                {
                    var shield_prev_ex = 0;
                    var shield_prev_ey = 0;
                    for (var shield_es = 0; shield_es <= 22; shield_es++)
                    {
                        var shield_eu = shield_es / 22;
                        var shield_ey = shield_cy - shield_h * 0.5 + shield_eu * shield_h;
                        var shield_ex = shield_cx + shield_sign * (shield_w * 0.49
                            + sin(shield_eu * pi * 1.5 + shield_p * 5 + shield_edge_line * 0.7)
                            * (7 + shield_edge_line * 4));
                        if (shield_es > 0)
                        {
                            draw_set_alpha(alpha * (1 - shield_fade) * (0.42 - shield_edge_line * 0.09));
                            draw_set_color(shield_edge_line == 0
                                ? make_color_rgb(132, 220, 224) : make_color_rgb(55, 145, 176));
                            draw_line_width(shield_prev_ex, shield_prev_ey, shield_ex, shield_ey,
                                3.2 - shield_edge_line * 0.65);
                        }
                        shield_prev_ex = shield_ex;
                        shield_prev_ey = shield_ey;
                    }
                }
            }

            // 盾心只有一道短促的折射亮痕，避免中央出现突兀的圆形核心。
            draw_set_alpha(alpha * (1 - shield_fade) * 0.72);
            draw_set_color(make_color_rgb(224, 250, 245));
            draw_line_width(shield_cx - 14 + shield_drift, shield_cy - 27,
                shield_cx + 8 + shield_drift, shield_cy - 4, 1.4);
            draw_line_width(shield_cx + 8 + shield_drift, shield_cy - 4,
                shield_cx - 3 + shield_drift, shield_cy + 22, 1.0);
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

        case 7: // 元素共鸣：四种有实体结构的元素灵体在肩部与头侧缓慢悬浮
        {
            var elem_cx = state_x;
            var elem_cy = state_y - 104;
            var elem_scale = 1.0;
            for (var elem_i = 0; elem_i < 4; elem_i++)
            {
                var elem_ang = state_t * (0.24 + elem_i * 0.025) + elem_i * 90 - 45;
                var elem_x = elem_cx + lengthdir_x(78, elem_ang);
                var elem_y = elem_cy + lengthdir_y(35, elem_ang)
                    + sin(state_t * 0.72 + elem_i * 1.7) * 5;
                var elem_col = (elem_i == 0) ? make_color_rgb(255,126,54)
                    : ((elem_i == 1) ? make_color_rgb(80,177,235)
                    : ((elem_i == 2) ? make_color_rgb(111,205,150) : make_color_rgb(177,132,225)));
                var elem_hi = (elem_i == 0) ? make_color_rgb(255,224,161)
                    : ((elem_i == 1) ? make_color_rgb(218,245,255)
                    : ((elem_i == 2) ? make_color_rgb(220,255,225) : make_color_rgb(242,222,255)));

                // 柔和投影让四枚灵体从角色轮廓前后分离。
                draw_set_alpha(0.18);
                draw_set_color(make_color_rgb(22,30,42));
                draw_ellipse(elem_x - 16, elem_y + 18, elem_x + 18, elem_y + 24, false);
                draw_set_alpha(0.88);
                if (elem_i == 0)
                {
                    // 火：三层向上卷起的焰瓣，底部收束、顶部开叉。
                    draw_set_color(make_color_rgb(157,43,19));
                    draw_triangle(elem_x-13,elem_y+13,elem_x+12,elem_y+13,elem_x+3,elem_y-22,false);
                    draw_set_color(elem_col);
                    draw_triangle(elem_x-9,elem_y+10,elem_x+7,elem_y+10,elem_x+1,elem_y-18,false);
                    draw_triangle(elem_x-2,elem_y+2,elem_x+13,elem_y-2,elem_x+8,elem_y-25,false);
                    draw_set_color(elem_hi);
                    draw_line_width(elem_x-2,elem_y+7,elem_x+2,elem_y-14,2);
                }
                else if (elem_i == 1)
                {
                    // 水：有厚度的水滴，暗侧面与偏心折射面分开绘制。
                    draw_set_color(make_color_rgb(35,92,151));
                    draw_triangle(elem_x,elem_y-24,elem_x-15,elem_y+5,elem_x+1,elem_y+17,false);
                    draw_set_color(elem_col);
                    draw_triangle(elem_x,elem_y-24,elem_x+1,elem_y+17,elem_x+14,elem_y+4,false);
                    draw_set_color(elem_hi);
                    draw_line_width(elem_x-2,elem_y-12,elem_x-8,elem_y+1,2);
                    draw_circle(elem_x+4,elem_y+4,2,false);
                }
                else if (elem_i == 2)
                {
                    // 风：羽形旋片由主羽轴、左右羽片和弧形尾梢组成，不是闪电折线。
                    draw_set_color(make_color_rgb(49,130,112));
                    draw_triangle(elem_x-15,elem_y+12,elem_x+15,elem_y-12,elem_x+3,elem_y-22,false);
                    draw_set_color(elem_col);
                    draw_triangle(elem_x-15,elem_y+12,elem_x+3,elem_y-22,elem_x+9,elem_y+3,false);
                    draw_set_color(elem_hi);
                    draw_line_width(elem_x-11,elem_y+10,elem_x+5,elem_y-17,2);
                    draw_line_width(elem_x-3,elem_y+1,elem_x+12,elem_y-5,1.2);
                }
                else
                {
                    // 土：悬浮晶簇有暗侧面、正面晶面与清晰晶脊。
                    draw_set_color(make_color_rgb(104,79,137));
                    draw_triangle(elem_x,elem_y-21,elem_x-15,elem_y+7,elem_x-2,elem_y+17,false);
                    draw_set_color(elem_col);
                    draw_triangle(elem_x,elem_y-21,elem_x-2,elem_y+17,elem_x+15,elem_y+6,false);
                    draw_set_color(elem_hi);
                    draw_line_width(elem_x,elem_y-16,elem_x+8,elem_y+4,1.8);
                    draw_line_width(elem_x,elem_y-16,elem_x-7,elem_y+5,1.2);
                }
                // 每枚元素只有一个稳定亮核，缓慢呼吸，不做四组抖动闪电。
                draw_set_alpha(0.72 + state_breathe * 0.16 + state_pulse * 0.12);
                draw_set_color(elem_hi);
                draw_circle(elem_x, elem_y - 2, 2.2, false);
            }
            // 四枚元素之间不再画连接闪电，只在角色胸前短暂浮现交汇印记。
            if (state_pulse > 0)
            {
                draw_set_alpha(state_pulse * 0.22);
                draw_set_color(make_color_rgb(190,225,245));
                draw_circle(elem_cx, elem_cy + 12, 18 + state_pulse * 8, false);
                draw_set_alpha(state_pulse * 0.75);
                draw_set_color(c_white);
                draw_circle(elem_cx, elem_cy + 12, 2 + state_pulse * 1.5, false);
            }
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
