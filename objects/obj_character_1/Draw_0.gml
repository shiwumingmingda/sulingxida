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
    var _tilts = [16, -22, 9];

    // 空间层次：光带在地面投下一片影子，让环绕看起来真的悬在空中（只在身后层画一次）
    if (!_front)
    {
        var _ring_gy = min(y + 150, room_height - 330);
        draw_set_alpha(0.22);
        draw_set_color(make_color_rgb(8, 12, 26));
        draw_ellipse(_cx - _rx * 1.05, _ring_gy - 14, _cx + _rx * 1.05, _ring_gy + 16, false);
        draw_set_alpha(0.12);
        draw_ellipse(_cx - _rx * 1.5, _ring_gy - 20, _cx + _rx * 1.5, _ring_gy + 24, false);
    }

    // 三道倾角各不相同的椭圆光带，像陀螺仪一样套在躯干上；按深度拆分前后半圈，近处粗而亮。
    for (var _layer = 0; _layer < 3; _layer++)
    {
        var _rot = _clock * (58 + _layer * 9) * (_layer == 1 ? -1 : 1) + _layer * 47;
        var _ct = dcos(_tilts[_layer]);
        var _st = dsin(_tilts[_layer]);
        var _rx_l = _rx + _layer * 8;
        var _ry_l = _ry + _layer * 4;
        var _px = 0, _py = 0;
        var _pfront = false;

        for (var _n = 0; _n <= 120; _n++)
        {
            var _a = _rot + _n * 3;
            var _bx = lengthdir_x(_rx_l, _a);
            var _by = lengthdir_y(_ry_l, _a);
            var _nx = _cx + _bx * _ct - _by * _st;
            var _ny = _cy + _bx * _st + _by * _ct;

            if (_n > 0)
            {
                var _cfront = (_ny >= _cy);

                if (_pfront == _cfront)
                {
                    if (_cfront == _front)
                    {
                        // 用线段两端的平均高度算远近，避免逐段跳变导致边缘闪烁
                        var _near = clamp((((_py + _ny) * 0.5) - _cy) / _ry_l * 0.5 + 0.5, 0, 1);
                        var _lw = (3.2 + _layer * 1.05) * (0.62 + 0.55 * _near);

                        // 宽而淡的外发光，柔化线边
                        draw_set_alpha(_front ? (0.08 + 0.08 * _near) : (0.06 + 0.06 * _near));
                        draw_set_color(_colors[_layer]);
                        draw_line_width(_px, _py, _nx, _ny, _lw * 2.4);

                        // 前后两半只拉开少量明暗，避免交界处像换了一种颜色
                        draw_set_alpha(_front ? (0.40 + 0.34 * _near) : (0.30 + 0.24 * _near));
                        draw_set_color(_colors[_layer]);
                        draw_line_width(_px, _py, _nx, _ny, _lw);

                        draw_set_alpha(_front ? (0.34 + 0.26 * _near) : (0.24 + 0.18 * _near));
                        draw_set_color(_lights[_layer]);
                        draw_line_width(_px, _py, _nx, _ny, max(0.9, _lw * 0.24));
                    }
                }
                else
                {
                    // 跨过中心线的线段在前后两层各补一笔，保证环是连续的，不再出现断层
                    draw_set_alpha(_front ? 0.55 : 0.40);
                    draw_set_color(_colors[_layer]);
                    draw_line_width(_px, _py, _nx, _ny, (3.2 + _layer * 1.05) * 0.85);
                    draw_set_alpha(_front ? 0.42 : 0.30);
                    draw_set_color(_lights[_layer]);
                    draw_line_width(_px, _py, _nx, _ny, 0.9);
                }
            }

            _px = _nx;
            _py = _ny;
            _pfront = (_ny >= _cy);
        }
    }

    // 四枚不同元素印记持续绕行（走第一道光带的倾斜轨道），近大远小。
    var _m_ct = dcos(_tilts[0]);
    var _m_st = dsin(_tilts[0]);
    for (var _i = 0; _i < 4; _i++)
    {
        var _a2 = _clock * (72 + _i * 7) * (_i mod 2 == 0 ? 1 : -1) + _i * 90;
        var _mx = lengthdir_x(_rx, _a2);
        var _my = lengthdir_y(_ry, _a2);
        var _sx = _cx + _mx * _m_ct - _my * _m_st;
        var _sy = _cy + _mx * _m_st + _my * _m_ct;
        var _d2 = clamp((_sy - _cy) / _ry, -1, 1);
        if ((_d2 > 0) != _front) continue;
        var _size = (7.2 + sin(_clock * 2.1 + _i * 1.4) * 1.2) * (0.7 + 0.6 * (0.5 + 0.5 * _d2));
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

// 元素共鸣的常驻灵体：和友谊的球、环一样分前后两层，转到身后的会被苏灵兮遮挡。
var _res_entry = noone;
if (instance_exists(obj_hand_controller) && is_array(obj_hand_controller.state_card_vfx))
{
    for (var _r = 0; _r < array_length(obj_hand_controller.state_card_vfx); _r++)
    {
        var _r_item = obj_hand_controller.state_card_vfx[_r];
        if (_r_item.owner == id && _r_item.card_id == 7) { _res_entry = _r_item; break; }
    }
}
var _res_element = 0;
if (_res_entry != noone)
{
    if (variable_struct_exists(_res_entry, "element")) _res_element = _res_entry.element;
    fx_resonance_spirits(x, y, _res_entry.timer, _res_entry.pulse / 24, _res_element, false);
}

// 风息庭的贴身风环：和友谊一样分前后两层，绕到身后的部分会被苏灵兮挡住。
var _garden_entry = noone;
if (instance_exists(obj_hand_controller) && is_array(obj_hand_controller.state_card_vfx))
{
    for (var _g = 0; _g < array_length(obj_hand_controller.state_card_vfx); _g++)
    {
        var _g_item = obj_hand_controller.state_card_vfx[_g];
        if (_g_item.owner == id && _g_item.card_id == 44) { _garden_entry = _g_item; break; }
    }
}
var _garden_y = min(y + 150, room_height - 330);
var _garden_pulse = 0;
if (_garden_entry != noone)
{
    _garden_pulse = (_garden_entry.pulse > 0) ? (_garden_entry.pulse / 18) * _garden_entry.pulse_strength : 0;
}

// 狂风·流羽：飘荡的风刃羽毛同样分前后两层，主要铺在身体周围的空气和地面上。
var _feather_on = instance_exists(obj_hand_controller)
    && variable_instance_exists(obj_hand_controller, "wind_feather_active")
    && obj_hand_controller.wind_feather_active;
var _feather_clock = current_time * 0.0009;

// 背半圈在人物之前绘制，角色精灵会自然遮挡它。
if (_garden_entry != noone)
    fx_wind_garden(x, _garden_y, _garden_entry.timer / 60, 1, _garden_pulse, 0.7, 1);
if (_feather_on)
    fx_wind_feathers(x, y, _feather_clock, false, 0.95);

// 友谊的背半圈
_friendship_draw_half(false, _friendship_on, _friendship_clock, x, y);
// 绘制角色本身
// 风息庭的施放演出：与常驻状态一样分前后两层（之前施放动画漏了分层）
if (instance_exists(obj_hand_controller))
{
    for (var _wgi = 0; _wgi < array_length(obj_hand_controller.card_vfx); _wgi++)
    {
        var _wg = obj_hand_controller.card_vfx[_wgi];
        if (_wg.kind != "wind_garden") continue;
        var _wgt = clamp(_wg.timer / _wg.duration, 0, 1);
        var _wga = min(clamp(_wgt * 7, 0, 1), clamp((1 - _wgt) * 6, 0, 1));
        fx_wind_garden(_wg.tx, min(_wg.ty + 150, room_height - 330), _wgt * 2.5,
            clamp(_wgt / 0.38, 0, 1), clamp((_wgt - 0.55) / 0.3, 0, 1), _wga, 1);
    }
}

draw_self();

if (instance_exists(obj_hand_controller))
{
    for (var _wgi2 = 0; _wgi2 < array_length(obj_hand_controller.card_vfx); _wgi2++)
    {
        var _wg2 = obj_hand_controller.card_vfx[_wgi2];
        if (_wg2.kind != "wind_garden") continue;
        var _wgt2 = clamp(_wg2.timer / _wg2.duration, 0, 1);
        var _wga2 = min(clamp(_wgt2 * 7, 0, 1), clamp((1 - _wgt2) * 6, 0, 1));
        fx_wind_garden(_wg2.tx, min(_wg2.ty + 150, room_height - 330), _wgt2 * 2.5,
            clamp(_wgt2 / 0.38, 0, 1), clamp((_wgt2 - 0.55) / 0.3, 0, 1), _wga2, 2);
    }
}
// 前半圈最后绘制，呈现在衣服前方。
_friendship_draw_half(true, _friendship_on, _friendship_clock, x, y);
if (_res_entry != noone)
{
    fx_resonance_spirits(x, y, _res_entry.timer, _res_entry.pulse / 24, _res_element, true);
}
if (_garden_entry != noone)
    fx_wind_garden(x, _garden_y, _garden_entry.timer / 60, 1, _garden_pulse, 0.7, 2);
if (_feather_on)
    fx_wind_feathers(x, y, _feather_clock, true, 1);

// 血条的位置
var bar_w = hp_bar_width;
var bar_h = hp_bar_height;
var bar_x = x - bar_w * 0.5;
var bar_y = y + hp_bar_offset_y + 60;

// 掉血残影：平滑跟随当前生命
if (!variable_instance_exists(id, "hp_shown")) hp_shown = hp;
hp_shown = lerp(hp_shown, hp, 0.14);
if (abs(hp_shown - hp) < 0.5) hp_shown = hp;

// 血条与数字
ui_hp_bar(bar_x, bar_y, bar_w, bar_h, clamp(hp / max_hp, 0, 1), clamp(hp_shown / max_hp, 0, 1));
ui_hp_text(x, bar_y + bar_h * 0.5, hp, max_hp);

// 护甲：血条下方的一排徽章（通用 / 物理 / 魔法）
var chip_h = hp_bar_height;
var chip_y = bar_y + bar_h + 8;
var permanent_armor = variable_instance_exists(id, "armor_general_permanent") ? armor_general_permanent : 0;
var has_armor = ui_armor_row(bar_x, chip_y, chip_h, armor_general + permanent_armor, armor_physical, armor_magic);

// 状态图标：护甲徽章显示时放在它下面
var status_y = has_armor ? chip_y + chip_h + 7 : chip_y;

draw_status_icons(id, bar_x, status_y);
// 倒计时图标显示在状态图标的下一行
draw_countdown_icons(id == obj_hand_controller.char_1 ? 1 : (id == obj_hand_controller.char_2 ? 2 : (id == obj_hand_controller.char_3 ? 3 : 4)), bar_x, status_y + 34);
