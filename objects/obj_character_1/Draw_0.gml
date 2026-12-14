// 阵亡：只画失去作战能力的形态，不画血条、护甲条和状态图标
if (is_dead)
{
    draw_self();
    exit;
}
/// obj_character_1 - Draw

// 友谊：状态存在期间使用独立时钟持续环绕，不依赖会衰减的脉冲计时器。
var _friendship_on = false;
if (instance_exists(obj_hand_controller) && is_array(obj_hand_controller.state_card_vfx))
{
    for (var _f = 0; _f < array_length(obj_hand_controller.state_card_vfx); _f++)
    {
        var _entry = obj_hand_controller.state_card_vfx[_f];
        if (_entry.owner == id && _entry.card_id == 57) { _friendship_on = true; break; }
    }
}
var _friendship_clock = current_time * 0.0004; // 友谊轨道也随持续状态整体放慢。
var _friendship_draw_half = function(_front, _active, _clock, _origin_x, _origin_y)
{
    if (!_active) return;
    var _cx = _origin_x;
    var _cy = _origin_y + 8; // 环绕角色躯干中心，而不是裙摆高度。
    var _rx = 154;
    var _ry = 48;
    var _colors = [make_color_rgb(241,132,166),make_color_rgb(235,190,112),
        make_color_rgb(126,190,232),make_color_rgb(151,207,164)];
    var _lights = [make_color_rgb(255,226,237),make_color_rgb(255,241,211),
        make_color_rgb(226,246,255),make_color_rgb(232,251,230)];

    // 三道横向椭圆光带，各自反向/错速旋转；按深度拆分前后半圈。
    for (var _layer = 0; _layer < 3; _layer++)
    {
        var _rot = _clock * (58 + _layer * 9) * (_layer == 1 ? -1 : 1) + _layer * 47;
        var _valid = false;
        var _px = 0, _py = 0;
        for (var _n = 0; _n <= 120; _n++)
        {
            var _a = _rot + _n * 3;
            var _is_front = sin(degtorad(_a)) < 0;
            var _nx = _cx + lengthdir_x(_rx + _layer * 8, _a);
            var _ny = _cy + lengthdir_y(_ry + _layer * 4, _a);
            if (_is_front == _front)
            {
                if (_valid)
                {
                    draw_set_alpha(_front ? 0.82 : 0.38);
                    draw_set_color(_colors[_layer]);
                    draw_line_width(_px,_py,_nx,_ny,3.4 + _layer * 1.15);
                    draw_set_alpha(_front ? 0.9 : 0.5);
                    draw_set_color(_lights[_layer]);
                    draw_line_width(_px,_py,_nx,_ny,0.75);
                }
                _px = _nx; _py = _ny; _valid = true;
            }
            else _valid = false;
        }
    }

    // 四枚不同元素印记持续绕行，轨迹与光带保持同一前后遮挡规则。
    for (var _i = 0; _i < 4; _i++)
    {
        var _a2 = _clock * (72 + _i * 7) * (_i mod 2 == 0 ? 1 : -1) + _i * 90;
        if ((sin(degtorad(_a2)) < 0) != _front) continue;
        var _sx = _cx + lengthdir_x(_rx, _a2);
        var _sy = _cy + lengthdir_y(_ry, _a2);
        var _size = 7.2 + sin(_clock * 2.1 + _i * 1.4) * 1.2;
        draw_set_alpha(_front ? 0.96 : 0.58);
        draw_set_color(_colors[_i]);
        draw_circle(_sx,_sy,_size * 2.1,false);
        draw_set_alpha(1);
        draw_circle(_sx,_sy,_size,false);
        draw_set_color(_lights[_i]);
        draw_circle(_sx - 1.5,_sy - 1.5,2.4,false);
        if (_i == 0)
        {
            draw_line_width(_sx-4,_sy+2,_sx+5,_sy-3,1.5);
            draw_line_width(_sx-1,_sy-5,_sx+3,_sy+4,1.0);
        }
        else if (_i == 1)
        {
            draw_line_width(_sx-5,_sy,_sx+5,_sy,1.4);
            draw_line_width(_sx,_sy-5,_sx,_sy+5,1.4);
        }
        else if (_i == 2)
        {
            draw_line_width(_sx,_sy-6,_sx+5,_sy,1.4);
            draw_line_width(_sx+5,_sy,_sx,_sy+6,1.4);
            draw_line_width(_sx,_sy+6,_sx-5,_sy,1.4);
            draw_line_width(_sx-5,_sy,_sx,_sy-6,1.4);
        }
        else
        {
            draw_line_width(_sx-4,_sy+3,_sx+4,_sy-3,1.4);
            draw_line_width(_sx-3,_sy-4,_sx+3,_sy+4,1.0);
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
};

// 背半圈在人物之前绘制，角色精灵会自然遮挡它。
_friendship_draw_half(false, _friendship_on, _friendship_clock, x, y);
// 绘制角色本身
draw_self();
// 前半圈最后绘制，呈现在衣服前方。
_friendship_draw_half(true, _friendship_on, _friendship_clock, x, y);

// 血条的位置
var bar_x = x - hp_bar_width * 0.5;
var bar_y = y + hp_bar_offset_y+60;

// 血条背景（深灰色）
draw_set_color(make_color_rgb(55, 55, 55));
draw_rectangle(
    bar_x,
    bar_y,
    bar_x + hp_bar_width,
    bar_y + hp_bar_height,
    false
);

// 计算剩余生命值比例，避免出现负数或超过上限
var hp_ratio = clamp(hp / max_hp, 0, 1);

// 绘制当前生命值（红色）
draw_set_color(make_color_rgb(220, 45, 45));

if (hp_ratio > 0)
{
    draw_rectangle(
        bar_x,
        bar_y,
        bar_x + hp_bar_width * hp_ratio,
        bar_y + hp_bar_height,
        false
    );
}

// 绘制血条边框（白色）
draw_set_color(c_white);
draw_rectangle(
    bar_x,
    bar_y,
    bar_x + hp_bar_width,
    bar_y + hp_bar_height,
    true
);

// 在血条中央绘制生命值数字
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_text(
    x,
    bar_y + hp_bar_height * 0.5,
    string(hp) + "/" + string(max_hp)
);

// 恢复文字对齐设置
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ----------------// ---------------------------------
// 护甲条：血条下方，三种护甲共用一条
// ---------------------------------
var total_armor = armor_general + armor_physical + armor_magic;

// 没有任何护甲就不显示
if (total_armor > 0)
{
    var ab_y = bar_y + hp_bar_height + 4;   // 血条下方留 4 像素
    var ab_h = hp_bar_height;               // 和血条一样粗

    // 背景
    draw_set_color(make_color_rgb(55, 55, 55));
    draw_rectangle(
        bar_x, ab_y,
        bar_x + hp_bar_width, ab_y + ab_h,
        false
    );

    // 从左到右：通用（白）→ 物理（黄）→ 魔法（紫）
    var armor_values = [armor_general, armor_physical, armor_magic];
    var armor_colors = [
        c_white,
        make_color_rgb(240, 200, 60),
        make_color_rgb(160, 90, 220)
    ];

    // 数字颜色：白、黄底用黑字，紫底用白字
    var armor_text_colors = [c_black, c_black, c_white];

    var seg_x = bar_x;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    for (var n = 0; n < 3; n++)
    {
        // 没有这种护甲就不画对应颜色，也不写数字
        if (armor_values[n] <= 0) continue;

        // 按占总护甲的比例分配宽度
        var seg_w = hp_bar_width * armor_values[n] / total_armor;

        draw_set_color(armor_colors[n]);
        draw_rectangle(
            round(seg_x), ab_y,
            round(seg_x + seg_w), ab_y + ab_h,
            false
        );

        // 这一段正中间显示这种护甲的数值
        draw_set_color(armor_text_colors[n]);
        draw_text(
            seg_x + seg_w * 0.5,
            ab_y + ab_h * 0.5,
            string(armor_values[n])
        );

        seg_x += seg_w;
    }

    // 边框
    draw_set_color(c_dkgray);
    draw_rectangle(
        bar_x, ab_y,
        bar_x + hp_bar_width, ab_y + ab_h,
        true
    );

    // 恢复默认设置
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
// 状态图标：放在血条下方；护甲条显示时放在护甲条下方
var status_y = bar_y + hp_bar_height + 4;

if (total_armor > 0)
{
    status_y += hp_bar_height + 4;
}

draw_status_icons(id, bar_x, status_y);
// 倒计时图标显示在状态图标的下一行
draw_countdown_icons(id == obj_hand_controller.char_1 ? 1 : (id == obj_hand_controller.char_2 ? 2 : (id == obj_hand_controller.char_3 ? 3 : 4)), bar_x, status_y + 30);