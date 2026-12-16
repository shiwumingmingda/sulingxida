
/// obj_hand_controller - Create Event
if (!variable_global_exists("chinese_font"))
    global.chinese_font = font_add("QingNiaoHuaGuangJianMeiHei-2.ttf", 24, false, false, 32, 65535);

// ============================================================
// 纯 GML 粒子系统 - 不需要新资源文件
// ============================================================
// 粒子数组格式: { x, y, vx, vy, life, max_life, size, type, color, gravity }
vfx_particles = [];

// 发射单个粒子的通用函数
vfx_spawn_particle = function(_x, _y, _vx, _vy, _life, _size, _type, _color, _gravity = 0, _pri = 1)
{
    var total = array_length(vfx_particles);

    if (total >= 340)
    {
        // 满了：普通粒子直接放弃；高优先级（命中爆发）可以顶掉一个快消失的低优先级粒子
        if (_pri < 2) return;

        var replace_index = -1;
        var replace_life = 999999;
        for (var pri_i = 0; pri_i < total; pri_i++)
        {
            var cand = vfx_particles[pri_i];
            var cand_pri = variable_struct_exists(cand, "pri") ? cand.pri : 1;
            var allow_equal = (_pri >= 3);   // 关键演出可以顶掉同级里快消失的粒子
            if ((cand_pri < _pri || (allow_equal && cand_pri == _pri)) && cand.life < replace_life)
            {
                replace_life = cand.life;
                replace_index = pri_i;
            }
        }
        if (replace_index < 0) return;
        array_delete(vfx_particles, replace_index, 1);
    }

    var p = {
        x: _x, y: _y,
        vx: _vx, vy: _vy,
        life: _life, max_life: _life,
        size: _size, type: _type,
        color: _color, gravity: _gravity,
        pri: _pri
    };
    vfx_particles[array_length(vfx_particles)] = p;
};

// 批量发射：火焰粒子（有上升力和拖尾）
vfx_burst_fire = function(_x, _y, _count, _intensity = 1)
{
    for (var i = 0; i < _count; i++)
    {
        var ang = random_range(30, 150); // 向上扇形
        var spd = random_range(1, 4) * _intensity;
        vfx_spawn_particle(_x + random_range(-6, 6), _y + random_range(-3, 3),
            lengthdir_x(spd, ang), lengthdir_y(spd, ang) - random_range(0, 1),
            random_range(18, 40), random_range(3, 7), "fire",
            random(3), -0.05); // 负重力 = 向上飘
    }
};

// 批量发射：风刃粒子（沿方向飞出）
vfx_burst_wind = function(_x, _y, _count, _ang, _speed = 4)
{
    for (var i = 0; i < _count; i++)
    {
        var spread = random_range(-25, 25);
        var s = random_range(2, _speed + 2);
        vfx_spawn_particle(_x + random_range(-5, 5), _y + random_range(-5, 5),
            lengthdir_x(s, _ang + spread), lengthdir_y(s, _ang + spread),
            random_range(10, 22), random_range(2, 5), "wind",
            c_white, 0);
    }
};

// 批量发射：冰碎片（爆裂扩散）
vfx_burst_ice = function(_x, _y, _count)
{
    for (var i = 0; i < _count; i++)
    {
        var ang = random(360);
        var spd = random_range(1, 5);
        vfx_spawn_particle(_x, _y,
            lengthdir_x(spd, ang), lengthdir_y(spd, ang),
            random_range(22, 45), random_range(2, 6), "ice",
            c_white, 0);
    }
};

// 批量发射：命中爆炸（火球/炸弹类）
vfx_burst_explosion = function(_x, _y, _count, _type = "fire")
{
    for (var i = 0; i < _count; i++)
    {
        var ang = random(360);
        var spd = random_range(2, 8);
        vfx_spawn_particle(_x, _y,
            lengthdir_x(spd, ang), lengthdir_y(spd, ang),
            random_range(15, 45), random_range(3, 8), _type,
            c_white, -0.02);
    }
};

// 发光粒子（加法混合时使用，点光源效果）
vfx_burst_glow = function(_x, _y, _count, _color)
{
    for (var i = 0; i < _count; i++)
    {
        var ang = random(360);
        var spd = random_range(0.3, 2.5);
        vfx_spawn_particle(_x, _y,
            lengthdir_x(spd, ang), lengthdir_y(spd, ang),
            random_range(12, 28), random_range(3, 9), "glow",
            _color, 0);
    }
};

// 屏幕震动
screen_shake_timer = 0;
screen_shake_duration = 0;
screen_shake_intensity = 0;
vfx_do_screen_shake = function(_intensity = 8, _duration = 12)
{
    screen_shake_timer = _duration;
    screen_shake_duration = _duration;
    screen_shake_intensity = _intensity;
};

// 测试用临时按钮：左上角
test_x1 = 20;
test_x2 = 190;
test_y1 = 20;
test_y2 = 70;

// 场上所有活着的角色的牌（各自 1~30 号里属于他们的牌），发现用
discover_pool_field = function()
{
    var pool = [];

    for (var n = 1; n <= 4; n++)
    {
        var who = variable_instance_get(id, "char_" + string(n));

        // 没入队或已阵亡的角色不算
        if (!char_is_alive(who)) continue;

        var card_range = character_get_card_range(n);

        if (array_length(card_range) == 0) continue;

        for (var cn = card_range[0]; cn <= card_range[1]; cn++)
        {
			if (!card_in_pool(cn)) continue
            var card_obj_n = card_get_object(cn);

            if (card_obj_n != -1)
            {
                pool[array_length(pool)] = card_obj_n;
            }
        }
    }

    return pool;
};










randomize();

// 固定界面坐标
display_set_gui_size(room_width, room_height);

// 十张卡牌
// 如果直接从战斗房间启动（没经过选人界面），用默认队伍，方便测试
if (!variable_global_exists("party"))
{
    global.party = [obj_character_1, obj_character_2];
}

// 按选择的角色组牌库
// 进入战斗时，记录当前拥有的所有牌（整局游戏的牌库）。
// 战斗中洗入的牌、消耗掉的牌都只影响抽牌堆和弃牌堆，不会改动这份记录
if (!variable_global_exists("card_collection") || is_undefined(global.card_collection))
{
    global.card_collection = build_card_pool(global.party);
}

// 本场战斗的牌堆：复制一份记录，再洗牌
card_pool = copy_array(global.card_collection);
// 测试用：临时多放两张 1 号牌，方便凑出三张。测完删掉

// 牌堆里存的是"卡牌记录"（对象 + 强化），合成过的牌在整场战斗里都保持强化
deck = array_shuffle(card_entries_from_objects(card_pool));
deck_index = 0;

// 手牌
hand = [];

// 地岳·镇垒强化岩盾的本回合状态。
rock_wall_ready = false;

// 弃牌堆：保存卡牌记录，而不是卡牌实例
discard_pile = [];

// 抽牌堆 / 弃牌堆查看界面
pile_view_active = false;
pile_view_cards = [];
pile_view_type = "deck";
pile_view_scroll = 0;
pile_view_columns = 5;
pile_view_card_scale = 1.3;
pile_view_row_height = 132;

// 纯代码绘制的苏灵兮卡牌特效队列，不依赖新增 Sprite。
card_vfx = [];
// 每场新战斗都从默认战场背景开始；寒灾只改变当前房间的运行时背景。
// 控制器的普通 Draw 只画地面残留。GUI 仍由 Draw GUI 单独绘制。
depth = 50;
var battle_bg_layer = layer_get_id("Background");
if (battle_bg_layer != -1)
{
    var battle_bg_element = layer_background_get_id(battle_bg_layer);
    if (battle_bg_element != -1)
    {
        layer_background_sprite(battle_bg_element, Sprite6);
        layer_background_stretch(battle_bg_element, false);
        layer_background_htiled(battle_bg_element, false);
        layer_background_vtiled(battle_bg_element, false);
    }
}
// 吟唱禁咒：先完整播放法阵展开，再开放四选一。
forbidden_discover_pending = false;
forbidden_discover_timer = 0;
// 消耗牌的燃烧退场动画：牌先离开手牌逻辑，再独立播放视觉演出。
exhaust_anims = [];
exhaust_card_start = function(_card)
{
    if (!instance_exists(_card)) return;
    _card.visible = false;
    // 状态牌结算后直接离场，不播放普通消耗牌的燃烧退场。
    if (card_get_type(_card.card_id) == CardType.STATUS)
    {
        with (_card) instance_destroy();
        return;
    }
    exhaust_anims[array_length(exhaust_anims)] = {
        card: _card, timer: 0, duration: 38,
        x: _card.x, y: _card.y,
        sx: _card.image_xscale, sy: _card.image_yscale,
        angle: _card.image_angle
    };
};
wind_feather_active = false;

// 寒灾背景切换：不跟着施放瞬间切，而是等风雪白雾铺到接近全白时再切，避免硬切。
// 房间重新进入时会由 Create 恢复默认背景。
apply_blizzard_background = function()
{
    var blizzard_bg_layer = layer_get_id("Background");
    if (blizzard_bg_layer == -1) return;
    var blizzard_bg_element = layer_background_get_id(blizzard_bg_layer);
    if (blizzard_bg_element == -1) return;

    layer_background_sprite(blizzard_bg_element, Spr_fengxuehuxiaodehanzai);
    layer_background_stretch(blizzard_bg_element, true);
    layer_background_htiled(blizzard_bg_element, false);
    layer_background_vtiled(blizzard_bg_element, false);
};

// ============================================================
// 禁咒风暴：巨型气旋绘制（螺旋弧臂 + 三层云团 + 风眼 + 雨拖尾 + 碎屑 + 漏斗 + 闪电）
// 释放演出和战斗期间的常驻环境层共用这一份绘制。
// ============================================================
draw_forbidden_storm_layer = function(_w, _h, _cx, _base_y, _alpha, _level, _time, _prog)
{
    if (_alpha <= 0) return;

    var _lv = clamp(_level, 1, 3);
    var _a = min(1.15, _alpha * (0.78 + _lv * 0.12));
    var _s = (1.55 + _lv * 0.28) * (0.55 + 0.45 * min(1, _prog * 1.4));
    var _sw = sprite_get_width(spr_forbidden_storm) * _s;
    var _sh = sprite_get_height(spr_forbidden_storm) * _s;
    var _top = _base_y - _sh;
    var _mouth_y = _top + _sh * 0.20;
    var _frame = clamp(floor(_prog * 19), 0, 19);
    var _spin = _time * (2.2 + _lv * 0.7);

    // 局部函数：不闭合椭圆弧（闭包只能用自己的参数）
    var _arc = function(_ax, _ay, _rx, _ry, _s2, _e, _wd)
    {
        var _n = max(4, ceil(abs(_e - _s2) / 15));
        var _lx = _ax + lengthdir_x(_rx, _s2);
        var _ly = _ay + lengthdir_y(_ry, _s2);
        for (var _k = 1; _k <= _n; _k++)
        {
            var _aa = lerp(_s2, _e, _k / _n);
            var _nx = _ax + lengthdir_x(_rx, _aa);
            var _ny = _ay + lengthdir_y(_ry, _aa);
            draw_line_width(_lx, _ly, _nx, _ny, _wd);
            _lx = _nx;
            _ly = _ny;
        }
    };

    // ---- 地面冲击：一圈圈向外扩散的尘环 ----
    gpu_set_blendmode(1);
    for (var _gri = 0; _gri < 3; _gri++)
    {
        var _grp = clamp(_prog * 1.35 - _gri * 0.20, 0, 1);
        if (_grp > 0)
        {
            var _grr2 = _sw * (0.18 + 0.52 * _grp);
            draw_set_alpha(_a * (0.24 - _gri * 0.055) * (1 - _grp * 0.55));
            draw_set_color(make_color_rgb(172, 214, 224));
            draw_ellipse(_cx - _grr2, _base_y - _grr2 * 0.20,
                _cx + _grr2, _base_y + _grr2 * 0.22, true);
        }
    }
    gpu_set_blendmode(0);

    // ---- 地面尘浪：贴地向外扫开的厚尘团，带上升的沙幕 ----
    for (var _gi = 0; _gi < 14; _gi++)
    {
        var _ga = _gi * (360 / 14) + _spin * 26;
        var _gd = _sw * (0.16 + 0.42 * frac(_gi * 0.37)) * (0.35 + 0.65 * _prog);
        var _gx = _cx + lengthdir_x(_gd, _ga);
        var _gy = _base_y + lengthdir_y(_gd * 0.18, _ga);
        var _grx = _sw * (0.055 + 0.045 * frac(_gi * 0.61));
        var _gry = _grx * 0.42;
        var _glift = _sw * 0.11 * frac(_gi * 0.53) * _prog;

        draw_set_alpha(_a * (0.26 + 0.12 * frac(_gi * 0.29)) * (1 - _prog * 0.35));
        draw_set_color(make_color_rgb(64, 92, 100));
        draw_ellipse(_gx - _grx, _gy - _gry - _glift,
            _gx + _grx, _gy + _gry - _glift * 0.35, false);
        draw_set_alpha(_a * (0.24 + 0.10 * frac(_gi * 0.71)) * (1 - _prog * 0.35));
        draw_set_color(make_color_rgb(198, 228, 234));
        draw_ellipse(_gx - _grx * 0.68, _gy - _gry * 0.95 - _glift,
            _gx + _grx * 0.42, _gy - _gry * 0.10 - _glift, false);
    }

    // ---- 被卷起抛飞的地面碎石与草屑 ----
    for (var _bi = 0; _bi < 20; _bi++)
    {
        var _ba = _bi * 47 + 13;
        var _bd = _sw * (0.10 + 0.48 * frac(_bi * 0.53)) * (0.3 + 0.7 * _prog);
        var _bx2 = _cx + lengthdir_x(_bd, _ba);
        var _by2 = _base_y + lengthdir_y(_bd * 0.18, _ba)
            - _sw * 0.26 * _prog * frac(_bi * 0.61);
        var _rr2 = 2 + 3 * frac(_bi * 0.31);
        var _brot = _ba + _spin * 90;

        draw_set_alpha(_a * 0.52);
        draw_set_color(_bi mod 3 == 0 ? make_color_rgb(152, 194, 168) : make_color_rgb(112, 126, 122));
        draw_triangle(
            _bx2 + lengthdir_x(_rr2, _brot), _by2 + lengthdir_y(_rr2, _brot),
            _bx2 + lengthdir_x(_rr2, _brot + 130), _by2 + lengthdir_y(_rr2, _brot + 130),
            _bx2 + lengthdir_x(_rr2, _brot + 245), _by2 + lengthdir_y(_rr2, _brot + 245), false);
    }

    // ---- 外圈尘带：绕风柱螺旋上升的几道气流 ----
    for (var _si2 = 0; _si2 < 3; _si2++)
    {
        var _sar = _sw * (0.40 + _si2 * 0.10);
        draw_set_alpha(_a * (0.18 - _si2 * 0.045));
        draw_set_color(make_color_rgb(188, 222, 230));
        _arc(_cx, _base_y - _sh * 0.26 - _si2 * _sh * 0.13, _sar, _sar * 0.26,
            _spin * (0.7 + _si2 * 0.28), _spin * (0.7 + _si2 * 0.28) + 250, 2.6);
    }

    // ---- 顶部云盘：漏斗口上方的暗云，让风柱不像贴上去的 ----
    for (var _ci = 0; _ci < 10 + _lv * 3; _ci++)
    {
        var _ca = _ci * (360 / (10 + _lv * 3)) + _spin * 16;
        var _cr = _sw * (0.30 + 0.12 * frac(_ci * 0.41));
        var _cpx = _cx + lengthdir_x(_cr, _ca);
        var _cpy = _mouth_y + lengthdir_y(_cr * 0.34, _ca);
        var _crr = _sw * (0.10 + 0.05 * frac(_ci * 0.23));

        draw_set_alpha(_a * 0.20);
        draw_set_color(make_color_rgb(34, 56, 66));
        draw_ellipse(_cpx - _crr, _cpy - _crr * 0.60,
            _cpx + _crr, _cpy + _crr * 0.70, false);
    }

    // ---- 主体：龙卷风精灵，底部贴住地面 ----
    draw_sprite_ext(spr_forbidden_storm, _frame,
        _cx - _sw * 0.5, _top, _s, _s, 0, c_white, _a);

    // ---- 旋转高光：漏斗口上两圈反向转动的亮弧 ----
    for (var _ri = 0; _ri < 2; _ri++)
    {
        var _rrx = _sw * (0.34 - _ri * 0.09);
        var _rry = _sh * (0.10 - _ri * 0.02);
        draw_set_alpha(_a * (0.28 - _ri * 0.10));
        draw_set_color(make_color_rgb(214, 246, 250));
        _arc(_cx, _mouth_y, _rrx, _rry,
            _spin * (1 + _ri * 0.6), _spin * (1 + _ri * 0.6) + 200, 3.0 - _ri);
    }

    // ---- 绕风柱旋转的碎屑 ----
    for (var _pi = 0; _pi < 10 + _lv * 6; _pi++)
    {
        var _u = frac(_pi * 0.317);
        var _py = lerp(_mouth_y + _sh * 0.05, _base_y - _sh * 0.03, _u);
        var _prad = _sw * (0.30 - 0.18 * _u) * (0.90 + 0.20 * frac(_pi * 0.71));
        var _pang = _spin * (1.6 + _u * 1.4) + _pi * 61;
        var _px = _cx + lengthdir_x(_prad, _pang);
        var _py2 = _py + lengthdir_y(_prad * 0.22, _pang);

        draw_set_alpha(_a * 0.50);
        draw_set_color(c_white);
        draw_circle(_px, _py2, 2 + 2.5 * (1 - _u), false);
    }
};

// ============================================================
// 禁咒风暴的常驻狂风：全屏持续吹动的气流与落叶，保证特效一直在动
// ============================================================
draw_forbidden_storm_wind = function(_w, _h, _alpha, _time)
{
    if (_alpha <= 0) return;

    // 气流：横向拉长的风线，快慢分层
    for (var _wi = 0; _wi < 26; _wi++)
    {
        var _depth = 0.35 + 0.65 * (((_wi * 7) mod 10) / 9);
        var _wx = frac(_wi * 0.1373 + _time * (0.004 + _depth * 0.010)) * (_w + 400) - 200;
        var _wy = _h * (0.06 + ((_wi * 11) mod 17) * 0.055) + sin(_time * 0.04 + _wi) * 18;
        var _wlen = (60 + 190 * _depth) * (0.85 + 0.30 * sin(_time * 0.05 + _wi * 1.7));

        draw_set_alpha(_alpha * (0.10 + 0.16 * _depth));
        draw_set_color(make_color_rgb(198, 230, 238));
        draw_line_width(_wx, _wy, _wx + _wlen, _wy - _wlen * 0.10, 1 + _depth * 1.8);
    }

    // 落叶：翻滚的叶片，被风一路推着走
    for (var _li = 0; _li < 16; _li++)
    {
        var _depth = 0.35 + 0.65 * (((_li * 5) mod 9) / 8);
        var _lx = frac(_li * 0.2017 + _time * (0.003 + _depth * 0.009)) * (_w + 360) - 180;
        var _ly = _h * (0.18 + ((_li * 7) mod 13) * 0.055)
            + sin(_time * 0.05 + _li * 2.1) * 26;
        var _lsize = (5 + 7 * _depth) * (1 + 0.15 * sin(_time * 0.09 + _li));
        var _lang = _time * (2.2 + _depth * 3.0) + _li * 47;

        draw_set_alpha(_alpha * (0.16 + 0.22 * _depth));
        draw_set_color(_li mod 3 == 0 ? make_color_rgb(126, 168, 128) : make_color_rgb(92, 134, 104));
        draw_ellipse(_lx - _lsize, _ly - _lsize * abs(sin(_lang)) - 1,
            _lx + _lsize, _ly + _lsize * abs(sin(_lang)) + 1, false);
    }
};

su_ground_fx = [];
su_guard_trails = [];
su_ward_age = -1;
su_ward_hit = 0;
card_vfx_add = function(_kind, _target, _ally = noone, _complex = false, _merge_level = 0, _card_id = -1)
{
    var caster = char_1;
    // 尘的演出以尘为起点
    if (string_pos("chen_", _kind) > 0 && instance_exists(char_2)) caster = char_2;

    var sx = instance_exists(caster) ? caster.x : room_width * 0.36;
    var sy = instance_exists(caster) ? caster.y : room_height * 0.55;

    // 攻击牌：所属角色刚从后场上场时，起点取前场站位，并等角色到位后再开始
    var start_delay = 0;
    if (instance_exists(caster) && variable_instance_exists(caster, "approach_timer") && caster.approach_timer > 0)
    {
        sx = front_x;
        sy = front_y;
        start_delay = caster.approach_timer;
    }
    var tx = instance_exists(_target) ? _target.x : sx;
    var ty = instance_exists(_target) ? _target.y : sy;

    if (_kind == "frost_shatter")
    {
        sx = tx - 240;
        sy = ty - 390;
    }
    if (_kind == "super_fireball")
    {
        // 超级火球的"聚集+发射"起始点 = 苏灵兮身前（胸口位置）
        sx = instance_exists(caster) ? caster.x + 40 : room_width * 0.42;
        sy = instance_exists(caster) ? caster.y - 10 : room_height * 0.5;
    }
    if (_kind == "chen_star_dots")
    {
        // 星星点点：从抽牌堆位置亮起
        sx = deck_pile_x;
        sy = deck_pile_y + 10;
    }

    var ally_x = instance_exists(_ally) ? _ally.x : sx;
    var ally_y = instance_exists(_ally) ? _ally.y : sy;

    if (!instance_exists(_target) && !instance_exists(_ally)) return;

    var duration = 28;
    if (_kind == "fireball") duration = 40;
    if (_kind == "wind_blade") duration = 25;
    if (_kind == "frost_fall") duration = 48;
    if (_kind == "fireball_volley") duration = 58;
    if (_kind == "super_fireball") duration = 156;
    if (_kind == "frost_chain") duration = 58;
    if (_kind == "rock_shield") duration = 50;
    if (_kind == "wind_wall" || _kind == "lava_ward") duration = 46;
    if (_kind == "wind_step") duration = 38;
    if (_kind == "wind_return") duration = 54;
    if (_kind == "wind_shield" || _kind == "wind_feather") duration = 44;
    if (_kind == "rock_bastion") duration = 48;
    if (_kind == "element_summon" || _kind == "starter_discover") duration = 48;
    if (_kind == "gourmet_pause") duration = 64;
    if (_kind == "mana_channel" || _kind == "energy_pulse") duration = 42;
    if (_kind == "fireball_enhance" || _kind == "wind_draw") duration = 44;
    if (_kind == "element_gather") duration = 66;
    if (_kind == "energy_pulse") duration = 58;
    if (_kind == "mana_channel") duration = 42;
    if (_kind == "palm_sun") duration = 62;
    if (_kind == "palm_sun_release") duration = 88;
    if (_kind == "focus_aura" || _kind == "starfire" || _kind == "tomorrow_vision") duration = 58;
    if (_kind == "star_orbit") duration = 48;
    if (_kind == "frost_guard" || _kind == "element_ember") duration = 52;
    if (_kind == "card_retain" || _kind == "starter_rush" || _kind == "countdown_magic") duration = 48;
    if (_kind == "compress_card") duration = 66;
    if (_kind == "compress_release") duration = 82;
    if (_kind == "feast_of_magic") duration = 72;
    if (_kind == "leisure_discard") duration = 66;
    if (_kind == "friendship_oath") duration = 58;
    if (_kind == "hearth_light" || _kind == "spell_echo") duration = 44;
    if (_kind == "homeward_flame" || _kind == "candle_flame" || _kind == "star_spark") duration = 52;
    if (_kind == "element_command") duration = 76;
    if (_kind == "element_affinity") duration = 86;

    if (_kind == "thousand_winds") duration = 76;
    if (_kind == "wind_garden") duration = 64;
    if (_kind == "forbidden_construct") duration = 72;
    if (_kind == "forbidden_elements") duration = 78;
    if (_kind == "forbidden_incantation") duration = 92;
    if (_kind == "forbidden_solar_breath") duration = 168;
    if (_kind == "forbidden_storm") duration = 120;
    if (_kind == "forbidden_blizzard") duration = 112;
    if (_kind == "forbidden_mountain") duration = 120;
    if (_kind == "cover_casting") duration = _complex ? 66 : 48;

    // 尘的演出时长
    if (_kind == "chen_comet") duration = 46;
    if (_kind == "chen_scatter") duration = 50;
    if (_kind == "chen_star_sense") duration = 58;
    if (_kind == "chen_star_seal") duration = 62;
    if (_kind == "chen_guest_star") duration = 42;
    if (_kind == "chen_polar_star") duration = 58;
    if (_kind == "chen_star_shield") duration = 54;
    if (_kind == "chen_star_dots") duration = 62;
    if (_kind == "chen_star_beam") duration = 68;
    if (_kind == "chen_same_path") duration = 52;
    if (_kind == "chen_star_pull") duration = 60;
    if (_kind == "chen_moon_pull") duration = 66;
    if (_kind == "chen_falling_star") duration = 62;
    if (_kind == "chen_grand_opening") duration = 70;
    if (_kind == "chen_walk_sky") duration = 62;
    if (_kind == "chen_divide") duration = 60;
    if (_kind == "chen_swift_star") duration = 54;
    if (_kind == "chen_share_dust") duration = 58;
    if (_kind == "chen_star_orbit") duration = 62;
    if (_kind == "chen_star_rain") duration = 66;
    if (_kind == "chen_longevity_star") duration = 68;
    if (_kind == "chen_shen_shang") duration = 64;
    if (_kind == "chen_dipper_strike") duration = 64;
    if (_kind == "chen_star_chain") duration = 60;
    if (_kind == "chen_star_wall") duration = 66;
    if (_kind == "chen_celestial_wheel") duration = 62;
    if (_kind == "chen_power_glyph") duration = 58;
    if (_kind == "chen_bow") duration = 64;
    if (_kind == "chen_pleiades") duration = 60;
    if (_kind == "chen_star_needle") duration = 34;
    if (_kind == "chen_white_tiger") duration = 78;
    if (_kind == "chen_showmanship") duration = 62;
    if (_kind == "chen_star_extinguish") duration = 62;
    if (_kind == "chen_sparse_star") duration = 58;
    if (_kind == "chen_self_mark") duration = 62;
    if (_kind == "chen_judge_eye") duration = 66;
    if (_kind == "chen_pretty") duration = 62;
    if (_kind == "chen_milky_way") duration = 66;
    if (_kind == "chen_assist_star") duration = 70;
    if (_kind == "chen_night_river") duration = 66;
    if (_kind == "chen_wish_star") duration = 62;
    if (_kind == "chen_supernova") duration = 78;
    if (_kind == "chen_dawn") duration = 70;
    if (_kind == "chen_first_page") duration = 62;
    if (_kind == "chen_voyage") duration = 72;
    if (_kind == "chen_cheer") duration = 70;
    if (_kind == "chen_galaxy") duration = 72;
    if (_kind == "chen_constellation") duration = 58;
    if (_kind == "chen_swap_deck") duration = 66;
    if (_kind == "chen_star_bath") duration = 64;
    if (_kind == "chen_star_descend") duration = 64;
    if (_kind == "chen_pluck_star") duration = 64;
    if (_kind == "chen_star_gift") duration = 46;
    if (_kind == "chen_star_letter") duration = 62;
    if (_kind == "chen_tomorrow") duration = 66;
    if (_kind == "chen_million_wishes") duration = 68;
    if (_kind == "chen_link_accent") duration = 56;

    // 尘的演出整体放慢一倍
    if (string_pos("chen_", _kind) > 0) duration *= 2;

    card_vfx[array_length(card_vfx)] = {
        kind: _kind,
        target: _target,
        target_angle: instance_exists(_target) ? _target.image_angle : 0,
        sx: sx, sy: sy,
        tx: tx, ty: ty,
        ally: _ally,
        ally_x: ally_x, ally_y: ally_y,
        complex: _complex,
        merge_level: _merge_level,
        card_id: _card_id,
        timer: -start_delay,
        duration: duration,
        // 必须先播完的演出：打开发现等全屏界面前要等它结束
        block_ui: (_kind == "chen_wish_star" || _kind == "chen_pluck_star"
            || _kind == "chen_tomorrow" || _kind == "chen_million_wishes"),
        bg_switched: false
    };
    if (_kind == "fireball" || _kind == "wind_blade" || _kind == "frost_fall" || _kind == "rock_shield")
    {
        var su_cast = card_vfx[array_length(card_vfx)-1];
        su_cast.phase = (current_time mod 997) * 0.037;
        var contacts = [0, 23, 11, 26, 24];
        su_cast.contact = contacts[_card_id];
        su_cast.splash = [];
        su_cast.ground_y = instance_exists(_target) ? _target.bbox_bottom : ty+115;
        // 木桩底座为 y+72 至 y+116 的椭圆，地裂从前缘下方露出。
        if (instance_exists(_target) && _target.object_index == obj_enemy_1 && _target.monster_id == MonsterId.DUMMY)
            su_cast.ground_y = ty+113;
        if (_card_id == 4 && instance_exists(_target))
        {
            su_cast.shield_x = (_target.bbox_left+_target.bbox_right)*0.5;
            su_cast.shield_h = max(150,_target.bbox_bottom-_target.bbox_top+14);
            su_cast.shield_w = _target.bbox_right-_target.bbox_left;
        }
        if (_card_id == 1)
        {
            for (var si = 0; si < array_length(enemies); si++)
            {
                var foe = enemies[si];
                if (instance_exists(foe) && foe != _target)
                    array_push(su_cast.splash, { tx: foe.x, ty: foe.y });
            }
        }
        return su_cast;
    }
};
// 必须先播完的演出还剩多少帧（没有则返回 0）
vfx_blocking_frames = function()
{
    var left = 0;
    for (var i = 0; i < array_length(card_vfx); i++)
    {
        var v = card_vfx[i];
        if (variable_struct_exists(v, "block_ui") && v.block_ui)
            left = max(left, v.duration - v.timer);
    }
    return left;
};

// 连携点缀：每回合最多播一次（不要一直播），每张卡的形态不同，颜色取连携角色的元素
link_accent_last_turn = -1;
link_accent_play = function(_card_id, _owner)
{
    if (!instance_exists(_owner) || _owner == char_2) return;
    if (link_accent_last_turn == turn_serial) return;

    link_accent_last_turn = turn_serial;
    card_vfx_add("chen_link_accent", _owner, noone, false, 0, _card_id);
};

// ============================================================
// 状态牌常驻特效：每个角色只保留当前状态牌的一套特效。
// cast 动画仍由 card_vfx 播放；这里负责常驻光环和触发脉冲。
// ============================================================
state_card_vfx = [];

// 阅读回合开始动画：先播放一次翻书，再逐项打开发现界面。
reading_flip_active = false;
reading_flip_timer = 0;
reading_flip_owner = noone;
reading_flip_pending = false;
reading_flip_pool = [];
reading_flip_count = 3;
reading_flip_tag = "";

// 四象：先完整播放48帧元素徽记展开，再延迟打开两次发现界面。
four_starters_pending = false;
four_starters_timer = 0;
four_starters_pool = [];
four_starters_count = 4;

// 每场战斗每张永久状态牌只登记一次，避免能力重复叠加。
battle_permanent_cards = [];
forbidden_storm_active = false;
forbidden_storm_damage = 0;
// 风暴等级 1→3：施放时 1 级，之后每个玩家回合提升一级；环境层一直保留到战斗结束。
forbidden_storm_level = 1;
forbidden_storm_fx_time = 0;
forbidden_storm_pulse = 0;
forbidden_frost_turns = 0;
// 炎息演出结束后才执行伤害；卡牌实例在等待期间保持隐藏但不销毁。
pending_solar_card = noone;
pending_solar_target = noone;
battle_permanent_card_seen = function(_card_id)
{
    for (var pci = 0; pci < array_length(battle_permanent_cards); pci++)
        if (battle_permanent_cards[pci] == _card_id) return true;

    battle_permanent_cards[array_length(battle_permanent_cards)] = _card_id;
    return false;
};

state_card_vfx_set = function(_owner, _card_id)
{
    if (!instance_exists(_owner)) return;

    // 同一张永久状态只保留一套特效；不同永久状态可以共存。
    // 任何新状态都会顶掉当前普通状态的特效；永久状态的特效不会被顶掉。
    for (var svi = array_length(state_card_vfx) - 1; svi >= 0; svi--)
    {
        if (state_card_vfx[svi].owner != _owner) continue;

        if (state_card_vfx[svi].card_id == _card_id)
        {
            if (card_state_is_permanent(_card_id)) return;
            array_delete(state_card_vfx, svi, 1);
            continue;
        }

        if (!card_state_is_permanent(state_card_vfx[svi].card_id))
            array_delete(state_card_vfx, svi, 1);
    }

    state_card_vfx[array_length(state_card_vfx)] = {
        owner: _owner,
        card_id: _card_id,
        timer: 0,
        pulse: 0,
        pulse_strength: 0
    };
};

resonance_pulse = function(_element)
{
    for (var ri = 0; ri < array_length(state_card_vfx); ri++)
    {
        var ring = state_card_vfx[ri];
        if (ring.card_id != 7 || ring.owner != char_1) continue;
        ring.element = _element;
        ring.pulse = 24;
    }
};

state_card_vfx_trigger = function(_owner, _card_id, _strength = 1)
{
    for (var svi = 0; svi < array_length(state_card_vfx); svi++)
    {
        if (state_card_vfx[svi].owner == _owner
        && state_card_vfx[svi].card_id == _card_id)
        {
            state_card_vfx[svi].pulse = 18;
            state_card_vfx[svi].pulse_strength = clamp(_strength, 0.5, 2);
        }
    }
};


// 洗牌动画状态
shuffle_fx_timer = 0;
shuffle_fx_duration = 54;
shuffle_fx_cards = 3;
deck_pile_x = 230;
deck_pile_y = room_height - 115;
discard_pile_x = room_width - 90;
discard_pile_y = room_height - 115;

pile_view_open = function(_type)
{
    for (var i = 0; i < array_length(pile_view_cards); i++)
        if (instance_exists(pile_view_cards[i]))
            with (pile_view_cards[i]) instance_destroy();

    pile_view_cards = [];
    pile_view_scroll = 0;
    pile_view_type = _type;

    var entries = [];
    if (_type == "deck")
    {
        for (var i = deck_index; i < array_length(deck); i++)
            entries[array_length(entries)] = deck[i];
    }
    else entries = discard_pile;

    for (var i = 0; i < array_length(entries); i++)
    {
        var preview = card_spawn_from_entry(entries[i], room_width * 0.5, room_height * 0.5);
        preview.visible = false;
        preview.image_xscale = pile_view_card_scale;
        preview.image_yscale = pile_view_card_scale;
        pile_view_cards[array_length(pile_view_cards)] = preview;
    }
    if (array_length(pile_view_cards) > 0)
        pile_view_row_height = max(132,
            sprite_get_height(pile_view_cards[0].sprite_index) * pile_view_card_scale + 28);
    else
        pile_view_row_height = 132;
    pile_view_active = true;
};

pile_view_close = function()
{
    for (var i = 0; i < array_length(pile_view_cards); i++)
        if (instance_exists(pile_view_cards[i]))
            with (pile_view_cards[i]) instance_destroy();
    pile_view_cards = [];
    pile_view_active = false;
};

// 占卜界面状态
scry_active = false;
scry_top = [];
scry_bottom = [];
scry_drag_card = noone;
scry_hover_card = noone;
scry_followups = [];
scry_starters_to_hand_free = false;
draw_after_scry = 0;
scry_scale = 0.58;
scry_confirm_x1 = room_width * 0.40;
scry_confirm_x2 = room_width * 0.60;
scry_confirm_y1 = room_height * 0.88;
scry_confirm_y2 = room_height * 0.96;
last_scry_bottom_count = 0;
// 摘星入梦：占卜期间是否要给自身/连携角色发奖励
scry_link_bonus = false;
scry_link_owner = noone;
// 星笺：本回合下一张牌减少的费用
next_card_discount = 0;
// 回合序号：用于判断一张牌是不是"本回合抽到的"
turn_serial = 0;
// 为一万个心愿摘下星星：是否已准备好把那张牌置回手牌
wish_return_armed = false;
wish_return_entry = noone;

// 弃牌堆选牌界面（拾愿）
discard_choice_active = false;
discard_choice_options = [];
discard_choice_max = 2;
discard_choice_scale = 1.5;
discard_choice_hover_card = noone;
discard_choice_x1 = room_width * 0.40;
discard_choice_x2 = room_width * 0.60;
discard_choice_y1 = room_height * 0.88;
discard_choice_y2 = room_height * 0.96;

// 判断鼠标是否位于旋转后的卡牌范围内。
card_point_inside_rotated = function(_card, _mx, _my, _extra_scale)
{
    if (!instance_exists(_card)) return false;
    var dx = _mx - _card.x;
    var dy = _my - _card.y;
    var a = _card.image_angle;
    var lx = dx * dcos(a) + dy * dsin(a);
    var ly = -dx * dsin(a) + dy * dcos(a);
    var hit_spr = card_get_rarity_sprite(_card, _card.sprite_index);
    var hw = sprite_get_width(hit_spr) * abs(_card.image_xscale) * _extra_scale * 0.5;
    var hh = sprite_get_height(hit_spr) * abs(_card.image_yscale) * _extra_scale * 0.5;
    return abs(lx) <= hw && abs(ly) <= hh;
};

// 绘制随卡牌旋转的边框。
draw_rotated_card_outline = function(_card, _extra_scale, _color)
{
    if (!instance_exists(_card)) return;
    var outline_spr = card_get_rarity_sprite(_card, _card.sprite_index);
    var hw = sprite_get_width(outline_spr) * abs(_card.image_xscale) * _extra_scale * 0.5;
    var hh = sprite_get_height(outline_spr) * abs(_card.image_yscale) * _extra_scale * 0.5;
    var a = _card.image_angle;
    var x1 = _card.x - hw * dcos(a) + hh * dsin(a);
    var y1 = _card.y - hw * dsin(a) - hh * dcos(a);
    var x2 = _card.x + hw * dcos(a) + hh * dsin(a);
    var y2 = _card.y + hw * dsin(a) - hh * dcos(a);
    var x3 = _card.x + hw * dcos(a) - hh * dsin(a);
    var y3 = _card.y + hw * dsin(a) + hh * dcos(a);
    var x4 = _card.x - hw * dcos(a) - hh * dsin(a);
    var y4 = _card.y - hw * dsin(a) + hh * dcos(a);
    draw_set_color(_color);
    draw_line(x1, y1, x2, y2);
    draw_line(x2, y2, x3, y3);
    draw_line(x3, y3, x4, y4);
    draw_line(x4, y4, x1, y1);
    draw_set_color(c_white);
};

// 当前正在拖动的卡牌
drag_card = noone;
drag_offset_x = 0;
drag_offset_y = 0;

// 角色所在的位置

// 我方（左侧）：前场靠近中间，后场两个站位在更左边的上下
front_x = room_width * 0.36;
front_y = room_height * 0.55;

back_slot_x = [room_width * 0.16, room_width * 0.16];
back_slot_y = [room_height * 0.35, room_height * 0.75];   // 下标 0 = 上方，1 = 下方



front_char = noone;
back_chars = [];

// 1~4 号角色的实例（没入队的是 noone）
char_1 = noone;
char_2 = noone;
char_3 = noone;
char_4 = noone;

var all_chars = [obj_character_1, obj_character_2, obj_character_3, obj_character_4];
party_insts = [];
for (var p = 0; p < array_length(global.party); p++)
{
    // 第 1 个在前场，第 2 个在后场上方，第 3 个在后场下方
	
    var px = (p == 0) ? front_x : back_slot_x[p - 1];
    var py = (p == 0) ? front_y : back_slot_y[p - 1];
	
    var inst = instance_create_layer(px, py, "Instances", global.party[p]);
	// 带入地图上记录的血量
if (variable_global_exists("party_hp") && p < array_length(global.party_hp))
{
    inst.max_hp = global.party_max_hp[p];
    inst.hp = global.party_hp[p];
}

// 苏灵兮生命上限调整。旧存档从 35 上限升级到 40 时，补上增加的 5 点当前生命，
// 保留角色原本已经损失的生命，不会把受伤角色直接回满。
if (global.party[p] == obj_character_1)
{
    var hp_cap_increase = max(0, 40 - inst.max_hp);
    inst.max_hp = 40;
    inst.hp = min(inst.hp + hp_cap_increase, inst.max_hp);

    if (variable_global_exists("party_max_hp") && p < array_length(global.party_max_hp))
        global.party_max_hp[p] = 40;
    if (variable_global_exists("party_hp") && p < array_length(global.party_hp))
        global.party_hp[p] = inst.hp;
}
party_insts[p] = inst;
    if (p == 0)
    {
        front_char = inst;
    }
    else
    {
        back_chars[array_length(back_chars)] = inst;
    }

    // 记录这是几号角色，卡牌效果里的 char_1 ~ char_4 要靠它找到对应的人
    for (var q = 0; q < 4; q++)
    {
        if (all_chars[q] == global.party[p])
        {
            variable_instance_set(id, "char_" + string(q + 1), inst);
        }
    }
}


// 让指定角色进入前场
bring_to_front = function(_char)
{
    if (!instance_exists(_char)) return;
	if (_char.is_dead) return;

    // 已经在前场就不用动
    if (_char == front_char) return;

    // 1. 把目标从后场队列里移除（后面的人自动左移补位）
    for (var k = 0; k < array_length(back_chars); k++)
    {
        if (back_chars[k] == _char)
        {
            array_delete(back_chars, k, 1);
            break;
        }
    }

    // 2. 前场有人：那个人排到后场队尾（右边），
    //    如果左边没人，它的下标就是 0，也就是自动站到左边
    if (front_char != noone && instance_exists(front_char))
    {
        back_chars[array_length(back_chars)] = front_char;
    }

    // 3. 目标上场
    front_char = _char;

    // 上场需要一小段时间：期间攻击特效先不开始，等角色到位再播
    _char.approach_timer = 16;
};

// 阵亡的角色，按阵亡顺序排列
dead_chars = [];

// 角色阵亡
character_die = function(_char)
{
    if (_char.is_dead) return;

    _char.is_dead = true;

    // 失去作战能力的形态
    if (variable_instance_exists(_char, "dead_spr"))
    {
        _char.sprite_index = _char.dead_spr;
    }
    else
    {
        _char.image_blend = c_dkgray;
    }

    // 从前场 / 后场移除
    if (front_char == _char)
    {
        front_char = noone;
    }
    else
    {
        for (var k = 0; k < array_length(back_chars); k++)
        {
            if (back_chars[k] == _char)
            {
                array_delete(back_chars, k, 1);
                break;
            }
        }
    }

    // 记录阵亡顺序：第 1 个退到后场下方，第 2 个退到后场上方
    dead_chars[array_length(dead_chars)] = _char;

    // 前场空了：后场上方活着的角色上场
    if (front_char == noone && array_length(back_chars) > 0)
    {
        front_char = back_chars[0];
        array_delete(back_chars, 0, 1);
    }

    // 没有活着的角色了：战斗失败
    if (front_char == noone)
    {
        battle_lost();
    }
};
// 把队伍当前血量写回全局记录（战斗胜利时调用）
party_save_hp = function()
{
    for (var p = 0; p < array_length(party_insts); p++)
    {
        if (instance_exists(party_insts[p]))
        {
            global.party_hp[p] = party_insts[p].hp;
        }
    }
};
// 敌人阵亡：直接消失，后面的敌人自动前移补位
// 敌人阵亡：直接消失，后面的敌人自动前移补位
enemy_die = function(_enemy)
{
    // 窃尸：其他敌人死亡时，带有窃尸的敌人恢复 8 点生命并获得 1 点力量
    for (var ck = 0; ck < array_length(enemies); ck++)
    {
        var thief = enemies[ck];

        if (thief != _enemy && instance_exists(thief) && get_status(thief, StatusType.CORPSE_THIEF) > 0)
        {
            heal_hp(thief, 8);
            add_status(thief, StatusType.STRENGTH, 1);
        }
    }

    // 从敌人列表移除（后面的敌人自动前移补位）
    for (var k = 0; k < array_length(enemies); k++)
    {
        if (enemies[k] == _enemy)
        {
            array_delete(enemies, k, 1);
            break;
        }
    }

    with (_enemy)
    {
        instance_destroy();
    }

    // 最后一个敌人阵亡后先挂起胜利，等待所有延迟效果与特效播放完成。
    if (array_length(enemies) == 0) battle_victory_pending = true;
};

battle_victory_pending = false;
battle_won = function()
{
    if (!battle_victory_pending) return;
    battle_victory_pending = false;
    if (variable_global_exists("dummy_mode") && global.dummy_mode)
    {
        global.dummy_mode = false;
        room_goto(rm_dummy_setup);
        return;
    }
    party_save_hp();
    start_reward();
};

// 战斗失败（占位）
battle_lost = function()
{
    su_ground_fx = [];
    su_guard_trails = [];
    su_ward_age = -1;
    su_ward_hit = 0;
    turn_state = "lost";
    if (variable_global_exists("dummy_mode") && global.dummy_mode)
    {
        global.dummy_mode = false;
        room_goto(rm_dummy_setup);
    }
};




// 敌人站位（右侧）：下标 0 = 前场，1 = 后场上方，2 = 后场下方
enemy_slot_x = [room_width * 0.64, room_width * 0.84, room_width * 0.84];
enemy_slot_y = [room_height * 0.55, room_height * 0.40, room_height * 0.70];

// 没经过地图、直接运行战斗房间时，随机一个弱怪遭遇，方便测试
if (variable_global_exists("dummy_mode") && global.dummy_mode)
{
    global.encounter = { start: [], reinf: [] };
}
else if (!variable_global_exists("encounter") || is_undefined(global.encounter))
{
    global.encounter = encounter_generate(0);
}

// 生成一个怪物放在第 _slot 个站位（0 = 前场，1 = 后场上方，2 = 后场下方）
spawn_enemy = function(_mid, _slot)
{
    var e = instance_create_layer(enemy_slot_x[_slot], enemy_slot_y[_slot], "Instances", obj_enemy_1);

    monster_setup(e, _mid);


    return e;
};

// 训练场空位属于阵型，站位按队列下标分配，不绑定敌人实例。
training_slots = [];
enemies = [];

if (variable_global_exists("dummy_mode") && global.dummy_mode)
{
    for (var ds = 0; ds < 3; ds++)
    {
        var chosen_mid = global.dummy_enemy_setup[ds];
        if (chosen_mid == -1) continue;
        array_push(training_slots,ds);
        enemies[array_length(enemies)] = spawn_enemy(chosen_mid, ds);
    }
}
else
{
    for (var ei = 0; ei < array_length(global.encounter.start); ei++)
        enemies[ei] = spawn_enemy(global.encounter.start[ei], ei);
}
if (variable_global_exists("dummy_mode") && global.dummy_mode && array_length(enemies) == 0)
    battle_victory_pending = true;

// 战斗回合数（第几个我方回合）
battle_round = 1;
// 末击留白与提示分别计时，均不占用敌方轮换时间。
turn_rest_frames = round(game_get_speed(gamespeed_fps)*1.10);
turn_banner_frames = max(1,round(game_get_speed(gamespeed_fps)*0.85));
turn_intro_frame = 0;
spr_turn_start = -1;

// 蛙的"令你下回合第一张牌费用+1"：pending 是敌人刚施加的，first 是当前回合生效的
pending_cost_up = 0;
first_cost_up = 0;

rotate_enemy_clockwise = function()
{
    var count_en = array_length(enemies);
    if (count_en<2) return;
    // 屏幕上的顺时针方向：前场 → 右上 → 右下 → 前场。
    var incoming = enemies[count_en-1];
    array_delete(enemies,count_en-1,1);
    array_insert(enemies,0,incoming);
    for (var li=0;li<count_en;li++)
    {
        var locked=enemies[li];
        if (instance_exists(locked) && variable_instance_exists(locked,"force_front") && locked.force_front)
        {
            if (li>0)
            {
                array_delete(enemies,li,1);
                array_insert(enemies,0,locked);
            }
            break;
        }
    }
};
// 敌人回合里正在轮到第几个敌人行动
// 敌人回合的步骤："attack" = 前场出手，"rotate" = 轮换站位
enemy_phase = "attack";
enemy_acted = 0;           // 本回合已经出手的敌人数
enemy_rotate_delay = 30;   // 出手后多少帧开始轮换（enemy_delay 是轮换后到下次出手的间隔）

// 敌人显示在普通角色图层后面


character_in_back = true;
// 固有牌优先放到牌堆顶，确保开局抽到。
var innate_ids = [115, 138, 146];
var innate_pos = 0;
for (var ii = 0; ii < array_length(innate_ids); ii++)
{
    var innate_obj = card_get_object(innate_ids[ii]);
    for (var di = innate_pos; di < array_length(deck); di++)
    {
        if (deck[di].obj != innate_obj) continue;
        var innate_entry = deck[di];
        array_delete(deck, di, 1);
        array_insert(deck, innate_pos, innate_entry);
        innate_pos++;
        break;
    }
}

// 初始抽取五张
for (var i = 0; i < 5 && deck_index < array_length(deck); i++)
{
    var card = card_spawn_from_entry(deck[deck_index], deck_pile_x, deck_pile_y);
    deck_index++;

    card.is_dealing = false;
    hand[array_length(hand)] = card;
    card_on_draw(card);
}
// 延迟触发的效果队列
pending_effects = [];

// 合成火球分步演出的临时信息
// 超级火球统一演出时间轴：Step 粒子与 Draw GUI 使用同一组帧数。
merge_fire_timing = {
    hand_end: 24,
    deck_start: 18,
    deck_end: 42,
    orbit_start: 42,
    orbit_end: 82,
    gather_burst_start: 118,
    launch_frame: 128,
    hit_ratio: 0.90,
    hit_min_frame: 140
};
merge_fire_info = noone;

// 下回合额外获得的费用（抽牌效果之外的加费）
next_turn_energy_bonus = 0;

// 抽 _n 张牌：手牌满了就停，抽牌堆空了就把弃牌堆洗回去
draw_cards = function(_n)
{
    repeat (_n)
    {
        // 手牌已满：不再抽
        if (array_length(hand) >= max_hand_size) break;

        // 抽牌堆空了：尝试把弃牌堆洗回去
        if (deck_index >= array_length(deck) && array_length(discard_pile) > 0)
        {
            // 弃牌堆洗回抽牌堆：触发洗牌动画。
            shuffle_fx_timer = shuffle_fx_duration;
            deck = array_shuffle(discard_pile);
            deck_index = 0;
            discard_pile = [];
        }

        // 有牌才抽
        if (deck_index < array_length(deck))
        {
            var new_card = card_spawn_from_entry(deck[deck_index], deck_pile_x, deck_pile_y);
            deck_index++;

            new_card.is_dealing = true;
            new_card.deal_start_x = deck_pile_x;
            new_card.deal_start_y = deck_pile_y;
            new_card.deal_progress = 0;
            new_card.deal_duration = 24;
            hand[array_length(hand)] = new_card;
            card_on_draw(new_card);
        }
    }    // 抽完牌后检查有没有可以合成的
    check_merge();
};



discard_choice_start = function(_show_count, _choose_count)
{
    if (discard_choice_active) return;

    var count = min(_show_count, array_length(discard_pile));
    if (count <= 0) return;

    var indices = [];
    for (var i = 0; i < array_length(discard_pile); i++) indices[i] = i;
    indices = array_shuffle(indices);

    discard_choice_options = [];
    discard_choice_max = _choose_count;
    for (var i = 0; i < count; i++)
    {
        var index = indices[i];
        var card = card_spawn_from_entry(discard_pile[index], room_width * 0.5, room_height * 0.47);
        card.visible = false;
        card.image_xscale = discard_choice_scale;
        card.image_yscale = discard_choice_scale;
        discard_choice_options[i] = { card: card, index: index, selected: false };
    }

    var card_w = sprite_get_width(discard_choice_options[0].card.sprite_index) * discard_choice_scale;
    var gap = (count > 1)
        ? max(0, min(card_w * 1.08, (room_width * 0.90 - card_w) / (count - 1)))
        : 0;
    for (var i = 0; i < count; i++)
    {
        var card = discard_choice_options[i].card;
        card.x = room_width * 0.5 + (i - (count - 1) * 0.5) * gap;
        card.y = room_height * 0.47;
    }
    discard_choice_hover_card = noone;

    discard_choice_active = true;
};

discard_choice_finish = function()
{
    var indices = [];
    for (var i = 0; i < array_length(discard_choice_options); i++)
        if (discard_choice_options[i].selected)
            indices[array_length(indices)] = discard_choice_options[i].index;

    // 从大到小删除，防止前面的删除改变后续下标。
    for (var i = 0; i < array_length(indices); i++)
    {
        for (var j = i + 1; j < array_length(indices); j++)
        {
            if (indices[j] > indices[i])
            {
                var temp = indices[i];
                indices[i] = indices[j];
                indices[j] = temp;
            }
        }
    }

    for (var i = 0; i < array_length(indices); i++)
    {
        var entry = discard_pile[indices[i]];
        array_delete(discard_pile, indices[i], 1);
        if (array_length(hand) < max_hand_size)
        {
            var card = card_spawn_from_entry(entry, room_width * 0.5, room_height - 115);
            card.is_dealing = true;
            hand[array_length(hand)] = card;
        }
        else
        {
            discard_pile[array_length(discard_pile)] = entry;
        }
    }

    for (var i = 0; i < array_length(discard_choice_options); i++)
        if (instance_exists(discard_choice_options[i].card))
            with (discard_choice_options[i].card) instance_destroy();

    discard_choice_options = [];
    discard_choice_active = false;
    check_merge();
};

scry_layout = function()
{
    var n_top = array_length(scry_top);
    var n_bottom = array_length(scry_bottom);
    var gap_top = min(165, room_width * 0.78 / max(n_top, 1));
    var gap_bottom = min(165, room_width * 0.78 / max(n_bottom, 1));

    for (var i = 0; i < n_top; i++)
    {
        var c = scry_top[i];
        if (!instance_exists(c) || c == scry_drag_card) continue;
        c.x = room_width * 0.5 + (i - (n_top - 1) * 0.5) * gap_top;
        c.y = room_height * 0.35;
        c.image_xscale = scry_scale;
        c.image_yscale = scry_scale;
    }

    for (var i = 0; i < n_bottom; i++)
    {
        var c = scry_bottom[i];
        if (!instance_exists(c) || c == scry_drag_card) continue;
        c.x = room_width * 0.5 + (i - (n_bottom - 1) * 0.5) * gap_bottom;
        c.y = room_height * 0.69;
        c.image_xscale = scry_scale;
        c.image_yscale = scry_scale;
    }
};

scry_start = function(_count)
{
    if (scry_active) return;

    if (deck_index >= array_length(deck) && array_length(discard_pile) > 0)
    {
        deck = array_shuffle(discard_pile);
        deck_index = 0;
        discard_pile = [];
    }

    var count = min(_count, array_length(deck) - deck_index);
    if (count <= 0)
    {
        var pending = scry_followups;
        scry_followups = [];
        for (var i = 0; i < array_length(pending); i++)
            card_apply_effect(pending[i].effect, pending[i].value, pending[i].target, pending[i].enemy);
        return;
    }

    scry_top = [];
    scry_bottom = [];
    repeat (count)
    {
        var entry = deck[deck_index++];
        var c = card_spawn_from_entry(entry, room_width * 0.5, room_height * 0.35);
        c.scry_entry = entry;
        c.visible = false;
        c.image_xscale = scry_scale;
        c.image_yscale = scry_scale;
        scry_top[array_length(scry_top)] = c;
    }

    scry_active = true;
    scry_drag_card = noone;
    hand_collapsed = false;
    scry_layout();
};

scry_finish = function()
{
    var top_entries = [];
    var bottom_entries = [];
    var to_hand = [];
    var bottom_count = 0;
    var take_starters_free = scry_starters_to_hand_free;

    for (var i = 0; i < array_length(scry_top); i++)
    {
        var c = scry_top[i];
        if (!instance_exists(c)) continue;
        var top_entry = card_entry_from_instance(c);
        if (take_starters_free && c.card_id >= 1 && c.card_id <= 4)
            to_hand[array_length(to_hand)] = top_entry;
        else
            top_entries[array_length(top_entries)] = top_entry;
    }

    for (var i = 0; i < array_length(scry_bottom); i++)
    {
        var c = scry_bottom[i];
        if (!instance_exists(c)) continue;
        var entry = card_entry_from_instance(c);

        if (take_starters_free && c.card_id >= 1 && c.card_id <= 4)
        {
            to_hand[array_length(to_hand)] = entry;
            continue;
        }

        // 步天、贯索、星笺、为一万个心愿摘下星星：放到牌堆底时改为置入手牌。
        if (c.card_id == 116 || c.card_id == 127 || c.card_id == 160 || c.card_id == 162)
        {
            to_hand[array_length(to_hand)] = entry;
            continue;
        }

        // 许下你的明天：放到牌堆底时费用减少1点。
        if (c.card_id == 161)
        {
            var cheaper = card_spawn_from_entry(entry, -1000, -1000);
            cheaper.cost = max(card_current_cost(cheaper) - 1, 0);
            entry = card_entry_from_instance(cheaper);
            with (cheaper) instance_destroy();
        }

        // 司怪：放到牌堆底时伤害提高3点。
        if (c.card_id == 137)
        {
            var temp = card_spawn_from_entry(entry, -1000, -1000);
            var updated_effects = card_copy_effects(card_current_effects(temp));
            if (array_length(updated_effects) > 0) updated_effects[0].amount += 3;
            temp.effects = updated_effects;
            entry = card_entry_from_instance(temp);
            with (temp) instance_destroy();
        }

        bottom_entries[array_length(bottom_entries)] = entry;
        bottom_count++;
    }

    // 摘星入梦：占卜到的每张自身或连携角色的牌，令对应角色获得1点魔力和护甲
    if (scry_link_bonus)
    {
        for (var link_i = 0; link_i < array_length(scry_top) + array_length(scry_bottom); link_i++)
        {
            var link_card = (link_i < array_length(scry_top))
                ? scry_top[link_i] : scry_bottom[link_i - array_length(scry_top)];
            if (!instance_exists(link_card)) continue;

            var link_owner = card_get_owner_instance(link_card.card_id);
            if (!instance_exists(link_owner)) continue;
            if (link_owner != char_2 && link_owner != scry_link_owner) continue;

            add_status(link_owner, StatusType.MAGIC_POWER, 1);
            add_armor(link_owner, ArmorType.GENERAL, 1 + get_status(link_owner, StatusType.DEXTERITY));
            card_vfx_add("chen_star_gift", link_owner);

            // 连携点缀：每回合最多一次，形态按卡牌区分
            link_accent_play(159, link_owner);
        }

        scry_link_bonus = false;
        scry_link_owner = noone;
    }

    for (var i = 0; i < array_length(scry_top); i++)
        if (instance_exists(scry_top[i])) with (scry_top[i]) instance_destroy();
    for (var i = 0; i < array_length(scry_bottom); i++)
        if (instance_exists(scry_bottom[i])) with (scry_bottom[i]) instance_destroy();

    // 左边第一张牌是下一张抽到的牌。
    var rebuilt = [];
    for (var i = 0; i < array_length(top_entries); i++) rebuilt[array_length(rebuilt)] = top_entries[i];
    for (var i = deck_index; i < array_length(deck); i++) rebuilt[array_length(rebuilt)] = deck[i];
    for (var i = 0; i < array_length(bottom_entries); i++) rebuilt[array_length(rebuilt)] = bottom_entries[i];
    deck = rebuilt;
    deck_index = 0;

    for (var i = 0; i < array_length(to_hand); i++)
    {
        if (array_length(hand) >= max_hand_size)
            discard_pile[array_length(discard_pile)] = to_hand[i];
        else
        {
            var returned = card_spawn_from_entry(to_hand[i], room_width * 0.5, room_height - 115);
            if (take_starters_free && to_hand[i].card_id >= 1 && to_hand[i].card_id <= 4)
            {
                returned.cost = 0;
                returned.cost_temporary = true;
            }
            returned.is_dealing = true;
            hand[array_length(hand)] = returned;
        }
    }

    scry_starters_to_hand_free = false;
    last_scry_bottom_count = bottom_count;
    scry_top = [];
    scry_bottom = [];
    scry_drag_card = noone;
    scry_hover_card = noone;
    scry_active = false;

    var followups = scry_followups;
    scry_followups = [];
    for (var i = 0; i < array_length(followups); i++)
    {
        var q = followups[i];
        var value = q.value;
        if (q.effect.type == EffectType.STAR_PROJECTILE
        && variable_struct_exists(q.effect, "bottom_count"))
            value = bottom_count * 2;
        card_apply_effect(q.effect, value, q.target, q.enemy);
    }

    // 星星点点：占卜结算后，把牌堆底亮起的星连成光线射向前场敌人
    if (bottom_count > 0 && array_length(enemies) > 0 && instance_exists(enemies[0]))
    {
        for (var dots_i = 0; dots_i < array_length(followups); dots_i++)
        {
            if (followups[dots_i].effect.type == EffectType.STAR_PROJECTILE)
            {
                card_vfx_add("chen_star_dots", enemies[0], noone, false, bottom_count);
                break;
            }
        }
    }

    // 回合开始的常规抽牌必须等紫微垣占卜确认后才执行。
    if (draw_after_scry > 0 && !scry_active)
    {
        var pending_draw = draw_after_scry;
        draw_after_scry = 0;
        draw_cards(pending_draw);
    }

    check_merge();
};

// 把手牌里的一张牌移除并销毁（不进弃牌堆）
remove_card_from_hand = function(_c, _burn = false)
{
    for (var k = 0; k < array_length(hand); k++)
    {
        if (hand[k] == _c)
        {
            array_delete(hand, k, 1);
            break;
        }
    }

    if (instance_exists(_c))
    {
        if (_burn) exhaust_card_start(_c);
        else with (_c) instance_destroy();
    }
};

// 正在播放的初始牌三合一动画队列
merge_sequences = [];

// 找到三张同名且强化等级相同的初始牌后，先播放约 1 秒动画，再执行合成。
check_merge = function()
{
    var queued_any = true;
    while (queued_any)
    {
        queued_any = false;
        for (var cid = 1; cid <= 4; cid++)
        {
            var same = [];
            var max_lvl = 0;
            for (var i = 0; i < array_length(hand); i++)
            {
                var c = hand[i];
                if (instance_exists(c) && c != drag_card && c.card_id == cid
                && !(variable_instance_exists(c, "merge_anim_active") && c.merge_anim_active))
                {
                    same[array_length(same)] = c;
                    max_lvl = max(max_lvl, card_merge_level(c));
                }
            }

            for (var lvl = 0; lvl <= max_lvl; lvl++)
            {
                var group = [];
                for (var gi = 0; gi < array_length(same); gi++)
                    if (card_merge_level(same[gi]) == lvl) group[array_length(group)] = same[gi];

                if (array_length(group) < 3) continue;

                var selected = [group[0], group[1], group[2]];
                var best = selected[0];
                var reading_bonus_in_group = false;
                for (var t = 0; t < 3; t++)
                {
                    if (variable_instance_exists(selected[t], "reading_bonus") && selected[t].reading_bonus)
                        reading_bonus_in_group = true;
                    if (t > 0 && card_power(selected[t]) > card_power(best)) best = selected[t];
                }

                var center_x = (selected[0].x + selected[1].x + selected[2].x) / 3;
                var center_y = (selected[0].y + selected[1].y + selected[2].y) / 3 - 28;
                var anim_cards = [];
                for (var t2 = 0; t2 < 3; t2++)
                {
                    var merge_card = selected[t2];
                    merge_card.merge_anim_active = true;
                    anim_cards[t2] = {
                        card: merge_card,
                        sx: merge_card.x,
                        sy: merge_card.y,
                        scale_x: merge_card.image_xscale,
                        scale_y: merge_card.image_yscale,
                        alpha: merge_card.image_alpha
                    };
                }

                merge_sequences[array_length(merge_sequences)] = {
                    cards: anim_cards,
                    best: best,
                    reading_bonus: reading_bonus_in_group,
                    center_x: center_x,
                    center_y: center_y,
                    start_time: current_time,
                    duration: 1000
                };
                queued_any = true;
                break;
            }
            if (queued_any) break;
        }
    }
};
// 把一张牌洗入抽牌堆：随机插到还没抽到的牌之间
shuffle_into_deck = function(_card_obj)
{
    if (_card_obj == -1) return;

    // 抽牌堆里还没抽的部分是 deck[deck_index ..]，随机选一个位置插入
    var remaining = array_length(deck) - deck_index;
    var pos = deck_index + irandom(remaining);

    array_insert(deck, pos, card_make_entry(_card_obj));
};

// 战斗结束时调用：把卡牌全部恢复成战斗开始时的样子
reset_cards_to_battle_start = function()
{
    forbidden_storm_active = false;
    forbidden_storm_damage = 0;
    forbidden_storm_level = 1;
    forbidden_storm_fx_time = 0;
    forbidden_storm_pulse = 0;
    forbidden_frost_turns = 0;
	countdowns = [];
    countdown_fire_queue = [];
    countdown_fire_delay = 0;
    active_countdown_name = "";
turn_played_ids = [];
combo_previous_card_id = -1;
starter_actions_this_turn = 0;
scry_starters_to_hand_free = false;
element_embers_active = false;
element_embers_count = 0;
campfire_active = false;
campfire_heal_amount = 0;
campfire_repeat_left = 0;
focus_guard_active = false;
relax_discard_count = 0;
if (instance_exists(char_1)) char_1.friendship_active = false;
discover_queue = [];
reading_flip_pending = false;
reading_flip_pool = [];
reading_flip_active = false;
reading_flip_timer = 0;
reading_flip_owner = noone;
battle_permanent_cards = [];
attack_used_this_turn = array_create(5, false);
attack_used_last_turn = array_create(5, false);
team_echo_used = array_create(5, false);
witch_chant_used = false;
starter_played_this_turn = array_create(5, false);
starfire_ready = false;
wind_blade_bonus = 0;
rock_wall_ready = false;
selection_active = false;
selection_cards = [];
selection_hover_card = noone;
selection_action = { kind: "" };
selection_queue = [];
end_turn_waiting = false;
    // 销毁手上所有卡牌实例
    for (var i = 0; i < array_length(hand); i++)
    {
        var c = hand[i];

        if (instance_exists(c))
        {
            with (c)
            {
                instance_destroy();
            }
        }
    }

    hand = [];
    drag_card = noone;
    hover_card = noone;

    // 用战斗开始时记录的牌重新组牌堆：洗入的牌消失，消耗掉的牌回来
    card_pool = copy_array(global.card_collection);
    deck = array_shuffle(card_entries_from_objects(card_pool));
    deck_index = 0;
    discard_pile = [];

    // 清掉没触发完的延迟效果和下回合加费
    pending_effects = [];
    next_turn_energy_bonus = 0;

    // 元素共鸣只在本场战斗有效
    // 本场战斗里获得的状态全部清掉（元素共鸣、力量、敏捷、剑招）
for (var ci = 1; ci <= 4; ci++)
{
    var cc = variable_instance_get(id, "char_" + string(ci));

    if (instance_exists(cc))
    {
        cc.armor_general_permanent = 0;
        clear_status(cc, StatusType.RESONANCE);
        clear_status(cc, StatusType.STRENGTH);
        clear_status(cc, StatusType.DEXTERITY);
        clear_status(cc, StatusType.TEMP_STRENGTH);
        clear_status(cc, StatusType.TEMP_MAGIC);
        clear_status(cc, StatusType.SWORD_FORM);
		clear_status(cc, StatusType.BLOOD);
		clear_status(cc, StatusType.DILIGENCE);
        clear_status(cc, StatusType.STARFIRE);
        clear_status(cc, StatusType.FROST_RAIN);
        clear_status(cc, StatusType.ROCK_WALL);
        clear_status(cc, StatusType.WITCH_CHANT);
    }
}
	// 发现界面和计数也一起重置
	for (var oi = 0; oi < array_length(discover_options); oi++)
{
    if (instance_exists(discover_options[oi]))
    {
        with (discover_options[oi])
        {
            instance_destroy();
        }
    }
}

discover_options = [];
discover_active = false;
discover_tag = "";
discover_46_unlocked = false;

// 状态牌记录和天赋计数
for (var si = 1; si <= 4; si++)
{
    var sc = variable_instance_get(id, "char_" + string(si));

    if (instance_exists(sc))
    {
        sc.state_card_id = 0;
    }
}

if (instance_exists(char_3))
{
    char_3.talent_count = 0;
    char_3.hp_lost_this_turn = false;
    char_3.hp_lost_last_turn = false;
    char_3.ancient_battlefield_active = false;
    char_3.blood_beast_active = false;
    char_3.red_tide_active = false;
    char_3.blood_boil_active = false;
    char_3.no_attack_this_turn = false;
    char_3.next_strength_bonus = 0;
    char_3.sword_song_charges = 0;
    char_3.sword_shadow_active = false;
    char_3.sword_shadow_used = false;
    char_3.unload_active = false;
    char_3.unload_used = false;
    char_3.scarlet_retain_active = false;
    char_3.history_active = false;
    char_3.history_used = false;
    char_3.endless_blood_war_active = false;
    char_3.pending_sword_form = 0;
    char_3.temp_sword_form = 0;
    char_3.temp_sword_form_active = false;
}
if (instance_exists(char_2))
{
    // 尘的战斗内计数与状态在新战斗开始时统一清空。
    char_2.starlight = 0;
    char_2.starlight_used = false;
    char_2.starlight_unlimited = false;
    char_2.scry_bonus = 0;
    char_2.mingche_active = false;
    char_2.attack_cards_used_battle = 0;
    char_2.assist_star_used = false;
    char_2.purple_star = false;
    char_2.star_damage_bonus_active = false;
    char_2.star_bond_active = false;
    char_2.team_echo_active = false;
    char_2.night_guard_active = false;
    char_2.star_walk_active = false;
    char_2.next_attack_bonus = 0;
    char_2.retreat_mark_target = noone;
    char_2.retreat_mark_turns = 0;
    char_2.showmanship_active = false;
    char_2.showmanship_hit = false;
    char_2.showmanship_bonus = 0;
}

};



// 角色3机制：打出攻击牌计数，满 discover_need 张触发"发现"
// 29 号牌打出后，本场战斗发现时可以出现 46 号牌
discover_46_unlocked = false;        
discover_active = false;    // 发现界面是否打开
discover_options = [];      // 三张备选牌（卡牌实例，不可见，由 Draw GUI 画出）
discover_scale = 1.5;       // 备选牌的显示大小（相对于手牌原始大小）

// ---------- 通用手牌选择界面 ----------
selection_active = false;
selection_mode = "single";
selection_filter_id = 0;       // 0=任意牌，-1=苏灵兮初始牌，正数=指定牌编号
selection_min = 1;
selection_max = 1;
selection_cards = [];
selection_action = { kind: "" };
selection_queue = [];

selection_has = function(_card)
{
    for (var i = 0; i < array_length(selection_cards); i++)
    {
        if (selection_cards[i] == _card) return true;
    }
    return false;
};

selection_can_select = function(_card)
{
    if (!instance_exists(_card)) return false;
    if (selection_filter_id == -1) return (_card.card_id >= 1 && _card.card_id <= 4);
    if (selection_filter_id == -2) return (card_get_owner(_card.card_id) > 0 && card_get_owner(_card.card_id) != 2);
    if (selection_filter_id > 0) return _card.card_id == selection_filter_id;
    return true;
};

selection_start = function(_filter, _mode, _min, _max, _action)
{
    // 先检查是否还有足够的候选牌，避免聚能重复选择时出现无法确认的空界面
    var available = 0;
    for (var ai = 0; ai < array_length(hand); ai++)
    {
        var candidate = hand[ai];
        if (!instance_exists(candidate)) continue;

        var allowed = (_filter == 0)
            || (_filter == -1 && candidate.card_id >= 1 && candidate.card_id <= 4)
            || (_filter == -2 && card_get_owner(candidate.card_id) > 0 && card_get_owner(candidate.card_id) != 2)
            || (_filter > 0 && candidate.card_id == _filter);

        if (allowed) available++;
    }

    if (available < _min)
    {
        warning_text = "没有足够的可选手牌";
        warning_timer = 60;
        return;
    }

    if (selection_active)
    {
        selection_queue[array_length(selection_queue)] = {
            filter_id: _filter, mode: _mode, min: _min, max: _max, action: _action
        };
        return;
    }

    selection_active = true;
    selection_filter_id = _filter;
    selection_mode = _mode;
    selection_min = _min;
    selection_max = _max;
    selection_cards = [];
    selection_action = _action;
    drag_card = noone;
    hover_card = noone;
    hand_collapsed = false;

    // 单选且恰好只有一张合法候选牌时，直接确认，不弹出选择界面。
    if (_mode == "single" && _min == 1 && _max == 1 && available == 1)
    {
        for (var auto_i = 0; auto_i < array_length(hand); auto_i++)
        {
            var auto_card = hand[auto_i];
            if (!instance_exists(auto_card)) continue;
            var auto_allowed = (_filter == 0)
                || (_filter == -1 && auto_card.card_id >= 1 && auto_card.card_id <= 4)
                || (_filter == -2 && card_get_owner(auto_card.card_id) > 0 && card_get_owner(auto_card.card_id) != 2)
                || (_filter > 0 && auto_card.card_id == _filter);
            if (auto_allowed)
            {
                selection_cards = [auto_card];
                selection_finish();
                break;
            }
        }
    }
};

selection_toggle = function(_card)
{
    if (!selection_can_select(_card)) return;

    var found = -1;
    for (var i = 0; i < array_length(selection_cards); i++)
    {
        if (selection_cards[i] == _card) { found = i; break; }
    }

    if (found >= 0)
    {
        array_delete(selection_cards, found, 1);
        return;
    }

    if (array_length(selection_cards) >= selection_max) return;
    selection_cards[array_length(selection_cards)] = _card;
};

selection_finish = function()
{
    if (array_length(selection_cards) < selection_min)
    {
        warning_text = "请至少选择" + string(selection_min) + "张牌";
        warning_timer = 60;
        return;
    }

    var picked = copy_array(selection_cards);
    var action = selection_action;

    switch (action.kind)
    {
        case "fireball_aoe":
        {
            var damage = card_current_damage(picked[0]) + 4;
            card_record_element_ember(picked[0].card_id);
            remove_card_from_hand(picked[0], true);
            var all_en = copy_array(enemies);
            for (var i = 0; i < array_length(all_en); i++)
            {
                if (instance_exists(all_en[i]))
                {
                    card_vfx_add("fireball_aoe", all_en[i]);
                    deal_damage(all_en[i], damage, DamageType.MAGIC);
                }
            }
        }
        break;

        case "wind_shield":
        {
            var total = 0;
            for (var i = 0; i < array_length(picked); i++)
            {
                if (instance_exists(picked[i])) total += card_current_damage(picked[i]);
            }
            for (var i = 0; i < array_length(picked); i++)
            {
                if (instance_exists(picked[i])) card_record_element_ember(picked[i].card_id);
                remove_card_from_hand(picked[i], true);
            }

            // 零张风刃时不产生护甲，也不单独触发敏捷或全局护甲加成
            if (array_length(picked) > 0)
            {
                var shield_amount = card_effect_value({ type: EffectType.ARMOR, amount: total * 2 });
                shield_amount += get_status(char_1, StatusType.DEXTERITY);
                if (get_status(char_1, StatusType.ROCK_WALL) > 0) shield_amount *= 2;

                add_armor(char_1, ArmorType.GENERAL, shield_amount);
                card_vfx_add("wind_shield", char_1);
            }
        }
        break;

        case "wind_assist_fire":
        {
            if (!instance_exists(picked[0])) break;
            card_record_element_ember(picked[0].card_id);
            remove_card_from_hand(picked[0], true);
            // 复用原有全区域火球强化逻辑。
            card_apply_effect(
                { type: EffectType.CUSTOM, action: "buff_fireballs_all", amount: 3 },
                3, noone, noone
            );
        }
        break;

        case "wind_feather":
        {
            card_record_element_ember(picked[0].card_id);
            remove_card_from_hand(picked[0], true);
            if (array_length(enemies) > 1)
            {
                var front_enemy = enemies[0];
                array_delete(enemies, 0, 1);
                enemies[array_length(enemies)] = front_enemy;
            }
            wind_blade_bonus += 2;
            wind_feather_active = true;
            card_vfx_add("wind_feather", char_1);
            // 确认消耗后才出现羽风，不在选择界面打开时提前触发。
        }
        break;

        case "rock_bind":
        {
            // 地岳·磐缚：消耗选中的岩盾，对前场敌人造成等同于苏灵兮护甲总和的物理伤害
            card_record_element_ember(picked[0].card_id);
            remove_card_from_hand(picked[0], true);

            for (var rock_vfx_i = 0; rock_vfx_i < array_length(enemies); rock_vfx_i++)
            {
                if (instance_exists(enemies[rock_vfx_i])) card_vfx_add("rock_bind", enemies[rock_vfx_i]);
            }

            if (array_length(enemies) > 0 && instance_exists(enemies[0]))
            {
                var rock_bind_damage = unit_armor_total(char_1) + get_status(char_1, StatusType.STRENGTH);
                deal_damage(enemies[0], rock_bind_damage, DamageType.PHYSICAL);
            }
        }
        break;

        case "frost_chain":
        {
            // 冰寒·霜索：消耗玩家选中的那张霜落，冻结拖拽指向的敌人
            card_record_element_ember(picked[0].card_id);
            remove_card_from_hand(picked[0], true);

            var frost_target = noone;
            if (variable_instance_exists(id, "frost_chain_hit")) frost_target = frost_chain_hit;
            if (!instance_exists(frost_target))
                frost_target = (array_length(enemies) > 0) ? enemies[0] : noone;

            if (instance_exists(frost_target))
                add_status(frost_target, StatusType.CHILL, 3);
        }
        break;

        case "convert_rockshield":
        {
            var chosen = picked[0];
            chosen.card_id = 4;
            chosen.sprite_index = object_get_sprite(card_get_object(4));
            chosen.image_index = 0;
            chosen.effects = card_copy_effects(card_get_effects(4));
            chosen.merge_level = 0;
            chosen.cost = card_get_cost(4);
            rock_wall_ready = true;
            card_vfx_add("rock_bastion", char_1);
            check_merge();
        }
        break;


        case "discard_starmark":
        {
            for (var i = 0; i < array_length(picked); i++)
            {
                if (!instance_exists(picked[i])) continue;
                var entry = card_entry_from_instance(picked[i]);
                entry.star_marked = true;
                discard_pile[array_length(discard_pile)] = entry;
                remove_card_from_hand(picked[i]);
            }
        }
        break;

        case "starlight_enable":
            if (instance_exists(picked[0]))
            {
                picked[0].starlight_enabled = true;
                // 同尘：星尘光链连到那张牌的拥有者身上
                var share_owner = card_get_owner_instance(picked[0].card_id);
                if (instance_exists(share_owner)) card_vfx_add("chen_share_dust", share_owner);
            }
            break;

        case "compress":
        {
            var chosen = picked[0];
            card_record_element_ember(chosen.card_id);
            var entry = card_entry_from_instance(chosen);
            var upgraded = card_spawn_from_entry(entry, -1000, -1000);
            card_double_effects(upgraded);
            var upgraded_entry = card_entry_from_instance(upgraded);
            with (upgraded) instance_destroy();
            remove_card_from_hand(chosen);
            countdown_add(1, 2, [
                { type: EffectType.ADD_ENTRY_TO_HAND, amount: 1, entry: upgraded_entry }
            ], "压缩");
            card_vfx_add("compress_card", char_1);
        }
        break;

        case "topdeck_draw_three":
        {
            var chosen = picked[0];
            if (instance_exists(chosen))
            {
                var top_entry = card_entry_from_instance(chosen);
                remove_card_from_hand(chosen);
                array_insert(deck, deck_index, top_entry);
                draw_cards(3);
            }
        }
        break;

        case "bottomdeck_draw_three":
        {
            // 换斗：将选中的手牌置入牌堆底，然后抽三张牌
            var chosen = picked[0];
            if (instance_exists(chosen))
            {
                var bottom_entry = card_entry_from_instance(chosen);
                remove_card_from_hand(chosen);
                deck[array_length(deck)] = bottom_entry;
                draw_cards(3);
                card_vfx_add("chen_swap_deck", char_2);
            }
        }
        break;

        case "mingche_end_turn":
        {
            if (array_length(picked) > 0 && instance_exists(picked[0]))
            {
                var chosen = picked[0];
                var entry = card_entry_from_instance(chosen);
                var insert_at = irandom_range(deck_index, array_length(deck));
                array_insert(deck, insert_at, entry);
                remove_card_from_hand(chosen);
            }
            end_player_turn();
        }
        break;
    }

    selection_active = false;
    selection_cards = [];
    selection_action = { kind: "" };

    // 聚能等效果可能连续要求选择多次，完成当前选择后继续下一项
    if (array_length(selection_queue) > 0)
    {
        var next_selection = selection_queue[0];
        array_delete(selection_queue, 0, 1);
        selection_start(next_selection.filter_id, next_selection.mode,
            next_selection.min, next_selection.max, next_selection.action);
    }
};

// 统一处理玩家回合结束；明澈的选牌完成后也会调用这里继续结算。
end_player_turn = function()
{
    if (turn_state != "player") return;
    wind_feather_active = false;

    if (char_is_alive(char_2) && char_2.star_walk_active)
        mark_random_deck_card();

    // 星星之火：本回合结束恢复4点；连携后接下来三个回合依次恢复3、2、1点。
    if (campfire_active && char_is_alive(char_1))
    {
        heal_hp(char_1, campfire_heal_amount);
        if (campfire_repeat_left > 0)
        {
            campfire_heal_amount = max(campfire_heal_amount - 1, 0);
            campfire_repeat_left--;
        }
        else
        {
            campfire_active = false;
            campfire_heal_amount = 0;
        }
    }

    // 元素余烬：本回合使用或消耗的初始牌数量转为下回合额外费用。
    if (element_embers_active)
        next_turn_energy_bonus += element_embers_count;
    element_embers_active = false;
    element_embers_count = 0;

    for (var ei = 0; ei < array_length(hand); ei++)
    {
        var ec = hand[ei];
        if (instance_exists(ec)) card_on_turn_end(ec);
    }

    var kept_cards = [];
    for (var i = 0; i < array_length(hand); i++)
    {
        var c = hand[i];
        if (!instance_exists(c)) continue;

        if (variable_instance_exists(c, "reading_bonus")) c.reading_bonus = false;

        // 烬战、杀念等效果授予的0费只持续当前回合；若卡牌因保留留在手牌，恢复原始费用。
        if (variable_instance_exists(c, "cost_temporary") && c.cost_temporary)
        {
            c.cost = card_get_cost(c.card_id);
            c.cost_temporary = false;
        }

        var is_ethereal_card = card_is_ethereal(c.card_id)
            || (variable_instance_exists(c, "ethereal") && c.ethereal);
        var can_retain_card = !is_ethereal_card
            && (card_has_retain(c.card_id)
                || (variable_instance_exists(c, "retain_once") && c.retain_once));

        if (can_retain_card)
        {
            c.retain_once = false;
            kept_cards[array_length(kept_cards)] = c;
        }
        else
        {
            if (!is_ethereal_card)
                discard_pile[array_length(discard_pile)] = card_entry_from_instance(c);

            with (c) instance_destroy();
        }
    }

    hand = kept_cards;
    if (char_is_alive(char_1) && get_status(char_1, StatusType.RESONANCE) > 0)
    {
        resonance_pulse(0);
        repeat (get_status(char_1, StatusType.RESONANCE))
        {
            countdown_add(1, 1, [{ type: EffectType.RESONANCE_HAND, amount: 1 }], "元素共鸣");
            countdowns[array_length(countdowns) - 1].silent_vfx = true;
        }
    }
    drag_card = noone;

    if (front_char == noone || !instance_exists(front_char))
    {
        front_char = noone;
        if (array_length(back_chars) > 0) bring_to_front(back_chars[0]);
    }

    attack_used_last_turn = copy_array(attack_used_this_turn);
    attack_used_this_turn = array_create(5, false);

    // 浸染只持续到本回合结束：若目标本回合未再受到伤害，则清除标记。
    for (var bi = 0; bi < array_length(enemies); bi++)
    {
        var blood_marked_enemy = enemies[bi];
        if (instance_exists(blood_marked_enemy)
        && variable_instance_exists(blood_marked_enemy, "blood_mark_next_damage"))
            blood_marked_enemy.blood_mark_next_damage = false;
    }

    turn_state = "enemy";
    enemy_timer = 0;
    enemy_phase = "attack";

    for (var hi = 0; hi < array_length(enemies); hi++)
        if (instance_exists(enemies[hi])) enemies[hi].has_acted = false;

    // 多人阵型先轮换，沿用首次出手前的等待时间完成移动。
    if (array_length(enemies)>1)
    {
        if (array_length(training_slots)>0) training_slots[0]=0;
        rotate_enemy_clockwise();
    }
    enemy_acted = 0;
};

// 左下：抽牌按钮（在"抽牌堆/弃牌堆"文字上方）
button_x1 = 25;
button_x2 = 190;
button_y1 = room_height - 150;
button_y2 = room_height - 80;

// 右下：回合结束按钮（在弃牌堆标题上方留出空隙）
end_button_x1 = room_width - 190;
end_button_x2 = room_width - 25;
end_button_y1 = room_height - 272;
end_button_y2 = room_height - 202;

// 按钮状态
button_flash = 0;


// 手牌显示状态
hand_collapsed = false;

// 右下角收起牌堆的位置
collapsed_x = room_width - 100;
collapsed_y = room_height - 100;

// 右下角：收起 / 展开手牌按钮（在弃牌堆下方）
hand_toggle_x1 = room_width - 150;
hand_toggle_y1 = room_height - 44;
hand_toggle_x2 = room_width - 20;
hand_toggle_y2 = room_height - 12;

// 收起后卡牌的显示尺寸
collapsed_scale = 0.22;
// 被选中、准备保留的手牌
selected_cards = [];

// 拖动开始时的位置
drag_start_x = 0;
drag_start_y = 0;
drag_start_mouse_x = 0;
drag_start_mouse_y = 0;

// 是否真的拖动过
drag_moved = false;

// 点击选择时，卡牌向上移动的距离
selected_offset_y = 28;
// 回合状态："player" 或 "enemy"
turn_state = "player";

// 敌人行动计时(让敌人"想一会儿"再出手)
enemy_timer = 0;
enemy_delay = 45;   // 60帧 = 1秒

// 费用
max_energy = 3;
energy = 3;

// 费用显示的位置：手牌右侧（按你的画面自己微调）
energy_x = room_width * 0.5 + 400;
energy_y = room_height - 115;

// "费用不足"提示
warning_text = "";
warning_timer = 0;
max_hand_size = 10;

// 悬停
hover_card = noone;
hover_raise = 40;                    // 悬停时上浮的像素
hover_scale = 1.08;                  // 悬停牌的放大倍数（1 = 不放大）
preview_height = room_height * 0.35; // 预览大图的显示高度
// 注意：check_merge 已在上方定义为分阶段动画队列版本；此处不再覆盖它。

// 开始发现：暂停游戏，在中央摆出随机三张剑招牌
// 开始发现：暂停游戏，从 _pool（卡牌对象数组）里随机摆出三张供选择

start_discover = function(_pool, _count, _tag)
{
    if (is_undefined(_tag)) _tag = "";

    // 默认抽取三张
    if (is_undefined(_count)) _count = 3;

    // 统一过滤不适用于当前队伍的连携牌，覆盖技能、天赋、状态和排队发现等所有入口。
    var filtered_pool = [];
    for (var discover_filter_index = 0; discover_filter_index < array_length(_pool); discover_filter_index++)
    {
        var candidate_id = card_get_id_from_object(_pool[discover_filter_index]);
        if (candidate_id >= 0 && !card_combo_allowed_for_party(candidate_id)) continue;
        filtered_pool[array_length(filtered_pool)] = _pool[discover_filter_index];
    }

    // 随机取牌（不重复）
    var pool = array_shuffle(filtered_pool);
    var n = min(_count, array_length(pool));

    if (n <= 0) return;

    // 备选牌之间的间距：按牌宽算
    var card_w = sprite_get_width(object_get_sprite(pool[0])) * discover_scale * 1.15;

    discover_options = [];

    for (var i = 0; i < n; i++)
    {
        var opt = card_spawn_from_entry(
            card_make_entry(pool[i]),
            room_width * 0.5 + (i - (n - 1) * 0.5) * card_w,
            room_height * 0.45
        );

        // 记下原始大小，放大显示
        opt.opt_base_xscale = opt.image_xscale;
        opt.opt_base_yscale = opt.image_yscale;
        opt.image_xscale *= discover_scale;
        opt.image_yscale *= discover_scale;
        opt.visible = false;

        discover_options[i] = opt;
    }

    hover_card = noone;
    discover_tag = _tag;
    discover_active = true;
};

request_discover = function(_pool, _count, _tag)
{
    if (is_undefined(_tag)) _tag = "";
    var req = { pool: _pool, count: is_undefined(_count) ? 3 : _count, tag: _tag };

    if (discover_active || vfx_blocking_frames() > 0)
    {
        discover_queue[array_length(discover_queue)] = req;
    }
    else
    {
        start_discover(req.pool, req.count, req.tag);
    }
};
// 选中其中一张：它进入手牌，另外两张消失，游戏继续
pick_discover = function(_chosen)
{
    for (var i = 0; i < array_length(discover_options); i++)
    {
        var opt = discover_options[i];

        if (opt != _chosen && instance_exists(opt))
        {
            with (opt)
            {
                instance_destroy();
            }
        }
    }

    // 禁咒选项不是加入手牌，而是在选中时立即结算其专属效果。
    if (discover_tag == "forbidden_spell")
    {
        var forbidden_spell_enemy = (array_length(enemies) > 0) ? enemies[0] : noone;

        if (_chosen.card_id == 61 && instance_exists(forbidden_spell_enemy))
        {
            // 炎息先完整播放飞行、黑白闪帧与蘑菇云；演出结束后才结算唯一一次伤害。
            pending_solar_card = _chosen;
            pending_solar_target = forbidden_spell_enemy;
            _chosen.visible = false;
            card_vfx_add("forbidden_solar_breath", forbidden_spell_enemy, char_1);
        }
        else
        {
            card_play_effects(_chosen, char_1, forbidden_spell_enemy);
            with (_chosen) instance_destroy();
        }
    }
    // 手牌已满时，选中的牌进入弃牌堆，避免发现界面突破手牌上限
    else if (array_length(hand) >= max_hand_size)
    {
        discard_pile[array_length(discard_pile)] = card_entry_from_instance(_chosen);
        with (_chosen) instance_destroy();

        warning_text = "手牌已满，发现的牌进入弃牌堆";
        warning_timer = 90;
    }
    else
    {
        // 选中的牌：从中央放大状态缩回手牌
        _chosen.hand_base_xscale = _chosen.opt_base_xscale;
        _chosen.hand_base_yscale = _chosen.opt_base_yscale;
        _chosen.visible = true;
        _chosen.is_dealing = true;

        hand[array_length(hand)] = _chosen;

        // 阅读发现的牌：本回合打出时额外获得1费。
        if (discover_tag == "reading") _chosen.reading_bonus = true;
        // 祈愿发现的牌保留一回合。
        if (discover_tag == "retain_once") _chosen.retain_once = true;
        if (discover_tag == "tomorrow_free")
        {
            _chosen.cost = 0;
            _chosen.cost_temporary = true;
        }

        check_merge();
    }

    discover_options = [];
    discover_active = false;
	// 有排队的发现：接着进行下一个
if (array_length(discover_queue) > 0 && vfx_blocking_frames() <= 0)
{
    var next_req = discover_queue[0];
    array_delete(discover_queue, 0, 1);
    start_discover(next_req.pool, next_req.count, next_req.tag);
}
};

// 把一张牌放进手牌；手牌满了就放进弃牌堆。_cost >= 0 时，这张牌的费用固定为 _cost
add_card_to_hand = function(_obj, _cost)
{
    var entry = card_make_entry(_obj);

    if (_cost >= 0)
    {
        entry.cost = _cost;
    }

    if (array_length(hand) >= max_hand_size)
    {
        discard_pile[array_length(discard_pile)] = entry;
        return;
    }

    var c = card_spawn_from_entry(entry, room_width * 0.5, room_height - 115);
    c.is_dealing = true;
    hand[array_length(hand)] = c;
};

// 弃置手牌里所有指定编号的牌（进入弃牌堆）
discard_cards_by_id = function(_id)
{
    for (var i = array_length(hand) - 1; i >= 0; i--)
    {
        var c = hand[i];

        if (instance_exists(c) && c.card_id == _id)
        {
            discard_pile[array_length(discard_pile)] = card_entry_from_instance(c);
            array_delete(hand, i, 1);

            with (c)
            {
                instance_destroy();
            }
        }
    }
};
// 全局护甲加成（提高获得护甲值的效果改这个）
global.armor_bonus = 0;
  if (!variable_global_exists("chinese_font"))
  {
      global.chinese_font = font_add("QingNiaoHuaGuangJianMeiHei-2.ttf", 24, false, false, 32, 65535);
  }
  
  // 带着阵亡状态进战斗的角色：开局就是阵亡形态
for (var p2 = 0; p2 < array_length(party_insts); p2++)
{
    if (variable_global_exists("party_hp") && p2 < array_length(global.party_hp) && global.party_hp[p2] <= 0)
    {
        character_die(party_insts[p2]);
    }
}
// ---------- 倒计时 ----------
countdowns = [];          // { owner: 角色编号, turns: 剩余回合, effects: [效果], name: 来源名称 }
countdown_fire_queue = [];
countdown_fire_delay = 0;
active_countdown_name = "";
turn_played_ids = [];     // 本回合打出过的牌编号
combo_previous_card_id = -1; // 最近一次使用的牌，用于下一张牌的连携判定
starter_actions_this_turn = 0;
element_embers_active = false;
element_embers_count = 0;
campfire_active = false;
campfire_heal_amount = 0;
campfire_repeat_left = 0;
focus_guard_active = false;
relax_discard_count = 0;
attack_used_this_turn = array_create(5, false);
attack_used_last_turn = array_create(5, false);
witch_chant_used = false;
starter_played_this_turn = array_create(5, false);
starfire_ready = false;
wind_blade_bonus = 0;
discover_queue = [];      // 排队等待的发现

countdown_add = function(_owner, _turns, _effects, _name = "")
{
    var label = _name;
    if (label == "") label = active_countdown_name;
    if (label == "") label = "倒计时";

    countdowns[array_length(countdowns)] = {
        owner: _owner,
        turns: _turns,
        effects: _effects,
        name: label
    };
};

// 倒计时到 0：立刻触发后续的效果（角色已阵亡就作废）
countdown_fire = function(_cd)
{
    var owner_inst = variable_instance_get(id, "char_" + string(_cd.owner));

    if (!char_is_alive(owner_inst)) return;

    // 女巫吟唱的天赋脉冲跟随倒计时实际触发，而不是在排入队列时提前播放。
    if (variable_struct_exists(_cd, "name") && _cd.name == "女巫吟唱")
        state_card_vfx_trigger(owner_inst, 43, 1.35);

    // 倒计时真正归零时，先在倒计时所属角色身上播放释放特效。
    // 「压缩」是金卡：封存的强化初始牌解封时使用专属的黄金棱晶爆发。
    // 其他倒计时仍使用通用法术释放效果。
    if (variable_struct_exists(_cd, "name") && _cd.name == "压缩")
        card_vfx_add("compress_release", noone, owner_inst);
    else if (variable_struct_exists(_cd, "name") && _cd.name == "掌中微日")
        card_vfx_add("palm_sun_release", noone, owner_inst);
    else if (variable_struct_exists(_cd, "name") && _cd.name == "凝聚魔力")
        card_vfx_add("mana_channel", noone, owner_inst);
    else if (!(variable_struct_exists(_cd, "silent_vfx") && _cd.silent_vfx))
        card_vfx_add("countdown_magic", noone, owner_inst);

    for (var k = 0; k < array_length(_cd.effects); k++)
    {
        var e = _cd.effects[k];

        if (variable_struct_exists(e, "conditional_no_attack")
        && e.conditional_no_attack
        && attack_used_last_turn[_cd.owner])
            continue;

        // 只有伤害或对敌方施加的状态才需要敌方目标
        var needs_enemy = (e.type == EffectType.DAMAGE
            || e.type == EffectType.DAMAGE_ARMOR_TOTAL
            || (e.type == EffectType.STATUS && !variable_struct_exists(e, "on_char")));

        var en = noone;
        if (needs_enemy && array_length(enemies) > 0) en = enemies[0];
        if (needs_enemy && !instance_exists(en)) continue;

        var fire_value = card_effect_value(e);

        // 倒计时获得护甲同样受敏捷、全局护甲加成与地岳·镇垒影响
        if (e.type == EffectType.ARMOR)
        {
            var armor_receiver = effect_target_char(e, owner_inst);
            if (instance_exists(armor_receiver))
            {
                fire_value += get_status(armor_receiver, StatusType.DEXTERITY);
                if (get_status(armor_receiver, StatusType.ROCK_WALL) > 0) fire_value *= 2;
            }
        }

        var counts_as_heart_attack = variable_struct_exists(e, "counts_as_attack_if_no_scarlet")
            && e.counts_as_attack_if_no_scarlet
            && character3_scarlet_hand_count() <= 0
            && instance_exists(en);

        var previous_countdown_name = active_countdown_name;
        active_countdown_name = variable_struct_exists(_cd, "name") ? _cd.name : "倒计时";
        card_apply_effect(e, fire_value, owner_inst, en);
        active_countdown_name = previous_countdown_name;

        // 心剑：伤害照常结算；若触发时手牌没有猩红，这次倒计时同时视为使用了一张攻击牌。
        // 在伤害结算前记录条件，避免击杀目标后遗漏攻击触发。
        if (counts_as_heart_attack && instance_exists(char_3))
        {
            turn_played_ids[array_length(turn_played_ids)] = 256;
            combo_previous_card_id = 256;
            attack_used_this_turn[3] = true;
            bring_to_front(char_3);

            if (char_3.blood_boil_active)
                add_status(char_3, StatusType.TEMP_STRENGTH, 1);

            add_status(char_3, StatusType.BLOOD, 1);
        }
    }
};

// 回合开始：所有倒计时 -1
countdown_tick = function()
{
    for (var i = array_length(countdowns) - 1; i >= 0; i--)
    {
        var cd = countdowns[i];
        cd.turns--;

        if (cd.turns <= 0)
        {
            array_delete(countdowns, i, 1);
            countdown_fire_queue[array_length(countdown_fire_queue)] = cd;
        }
    }
};

// 令某角色所有倒计时增减 _delta（灵光一现）
countdown_shift = function(_owner, _delta)
{
    for (var i = array_length(countdowns) - 1; i >= 0; i--)
    {
        var cd = countdowns[i];

        if (cd.owner != _owner) continue;

        cd.turns += _delta;

        if (cd.turns <= 0)
        {
            // 由灵光一现直接减到 0 的倒计时：施法本身已经有拨钟演出，这里不再重复播放时针动画。
            cd.silent_vfx = true;
            array_delete(countdowns, i, 1);
            countdown_fire_queue[array_length(countdown_fire_queue)] = cd;
        }
    }
};

// 移除某个角色由指定效果类型创建的倒计时（状态被替换时使用）
countdown_remove_effect = function(_owner, _effect_type)
{
    for (var i = array_length(countdowns) - 1; i >= 0; i--)
    {
        var cd = countdowns[i];
        if (cd.owner != _owner) continue;

        var matched = false;
        for (var k = 0; k < array_length(cd.effects); k++)
        {
            if (cd.effects[k].type == _effect_type)
            {
                matched = true;
                break;
            }
        }

        if (matched) array_delete(countdowns, i, 1);
    }
};

// ---------- 手牌和牌堆操作 ----------

// 手牌里有没有这个编号的牌（不算 _exclude 这一张）
hand_has_card = function(_card_id, _exclude)
{
    for (var i = 0; i < array_length(hand); i++)
    {
        var c = hand[i];

        if (c != _exclude && instance_exists(c) && c.card_id == _card_id) return true;
    }

    return false;
};

// 消耗手牌里一张指定编号的牌（直接销毁，不进弃牌堆）
consume_from_hand = function(_card_id)
{
    for (var i = 0; i < array_length(hand); i++)
    {
        var c = hand[i];

        if (instance_exists(c) && c.card_id == _card_id)
        {
            array_delete(hand, i, 1);
            exhaust_card_start(c);
            return true;
        }
    }

    return false;
};

// 令手牌里所有指定编号的牌伤害 +N
buff_hand_damage = function(_card_id, _n)
{
    for (var i = 0; i < array_length(hand); i++)
    {
        var c = hand[i];

        if (instance_exists(c) && c.card_id == _card_id)
        {
            c.effects = effects_add_damage(card_current_effects(c), _n);
        }
    }
};

// 令手牌里所有的牌保留一回合
retain_all_hand = function()
{
    for (var i = 0; i < array_length(hand); i++)
    {
        if (instance_exists(hand[i])) hand[i].retain_once = true;
    }
};

// 把一张指定编号的牌置入手牌（手牌满了进弃牌堆）。_cost >= 0 固定费用，_bonus 是伤害加成
add_card_to_hand_id = function(_card_id, _cost, _bonus)
{
    var o = card_get_object(_card_id);

    if (o == -1) return;

    var entry = card_make_entry(o);

    if (_cost >= 0) entry.cost = _cost;

    if (_bonus != 0)
    {
        entry.effects = effects_add_damage(card_get_effects(_card_id), _bonus);
    }

    if (array_length(hand) >= max_hand_size)
    {
        discard_pile[array_length(discard_pile)] = entry;
        return;
    }

    var c = card_spawn_from_entry(entry, room_width * 0.5, room_height - 115);
    c.is_dealing = true;
    hand[array_length(hand)] = c;

    check_merge();
};

// 从抽牌堆里抽取指定编号的牌（最多 _n 张）
draw_specific = function(_card_id, _n)
{
    var o = card_get_object(_card_id);
    var got = 0;

    for (var i = array_length(deck) - 1; i >= deck_index && got < _n; i--)
    {
        if (deck[i].obj != o) continue;
        if (array_length(hand) >= max_hand_size) break;

        var c = card_spawn_from_entry(deck[i], room_width * 0.5, room_height - 115);
        c.is_dealing = true;
        hand[array_length(hand)] = c;
        card_on_draw(c);

        array_delete(deck, i, 1);
        got++;
    }

    check_merge();
};

// 移动至后场：后场上方的角色上场，前场的这个角色退到后场

send_enemy_to_back = function(_enemy)
{
    for (var i = 0; i < array_length(enemies); i++)
    {
        if (enemies[i] != _enemy) continue;
        array_delete(enemies, i, 1);
        enemies[array_length(enemies)] = _enemy;
        break;
    }
};

bring_enemy_to_front = function(_enemy)
{
    for (var i = 0; i < array_length(enemies); i++)
    {
        if (enemies[i] != _enemy) continue;
        array_delete(enemies, i, 1);
        array_insert(enemies, 0, _enemy);
        break;
    }
};

mark_random_deck_card = function()
{
    if (deck_index < array_length(deck))
    {
        var pick = irandom_range(deck_index, array_length(deck) - 1);
        deck[pick].star_marked = true;
    }
    else if (array_length(discard_pile) > 0)
    {
        var pick = irandom(array_length(discard_pile) - 1);
        discard_pile[pick].star_marked = true;
    }
};

send_to_back = function(_char)
{
    if (!char_is_alive(_char)) return;
    if (front_char != _char) return;
    if (array_length(back_chars) == 0) return;

    bring_to_front(back_chars[0]);
};

// 前后场轮换：前场角色退至后场，后场角色进入前场
rotate_character = function(_char)
{
    if (!char_is_alive(_char)) return;

    if (front_char == _char)
    {
        send_to_back(_char);
    }
    else
    {
        bring_to_front(_char);
    }
};

// 本角色所有能发现的牌
discover_pool_char = function(_n)
{
    var pool = [];
    var card_range = character_get_card_range(_n);

    if (array_length(card_range) == 0) return pool;

    for (var cn = card_range[0]; cn <= card_range[1]; cn++)
    {
        if (!card_in_pool(cn)) continue;

        var o = card_get_object(cn);

        if (o != -1) pool[array_length(pool)] = o;
    }

    return pool;
};



// 战斗奖励
reward_options = [];
reward_gold = 0;
reward_scale = 1.3;

skip_x1 = room_width * 0.5 - 90;
skip_x2 = room_width * 0.5 + 90;
skip_y1 = room_height * 0.84;
skip_y2 = room_height * 0.84 + 50;

// 开始奖励：金币 3~5，然后三选一卡牌
start_reward = function()
{
    if (!variable_global_exists("gold")) global.gold = 0;

    reward_gold = irandom_range(3, 5);
    global.gold += reward_gold;

    var ids = reward_roll_cards(3);
    var n = array_length(ids);

    reward_options = [];

    if (n > 0)
    {
        var card_w = sprite_get_width(object_get_sprite(card_get_object(ids[0]))) * reward_scale * 1.15;

        for (var i = 0; i < n; i++)
        {
            var opt = card_spawn_from_entry(
                card_make_entry(card_get_object(ids[i])),
                room_width * 0.5 + (i - (n - 1) * 0.5) * card_w,
                room_height * 0.5
            );

            opt.image_xscale *= reward_scale;
            opt.image_yscale *= reward_scale;
            opt.visible = false;

            reward_options[i] = opt;
        }
    }

    su_ground_fx = [];
    su_guard_trails = [];
    su_ward_age = -1;
    su_ward_hit = 0;
    turn_state = "reward";
};

// 选择（或跳过）奖励后离开：选中的牌加入牌组，回到地图
finish_reward = function(_chosen)
{
    if (_chosen != noone)
    {
        global.card_collection[array_length(global.card_collection)] = _chosen.object_index;
    }

    room_goto(rm_map);
};

// 苏灵兮天赋：战斗开始后倒计时2，发现一张初始牌；触发后会自动安排下一次倒计时。
if (char_is_alive(char_1))
{
    countdown_add(1, 2, [
        { type: EffectType.CUSTOM, action: "sulingxi_talent", amount: 1 }
    ], "元素法师");
}

// ============================================================
// 木桩调试面板（测试用）：左上角开关按钮 + 顶部面板里的快捷操作
// ============================================================
dbg_btn_x1 = 20;
dbg_btn_x2 = 190;
dbg_btn_y1 = 80;
dbg_btn_y2 = 130;

dbg_panel_x1 = 470;
dbg_panel_y1 = 16;
dbg_panel_x2 = 1904;
dbg_panel_y2 = 230;

dbg_panel_open = false;
dbg_tip_text = "";
dbg_tip_timer = 0;

// 面板的行标题和按钮：Step 用按钮矩形判断点击，Draw GUI 用同一份数据绘制
dbg_labels = [];
dbg_buttons = [];

dbg_add_label = function(_text, _x, _y)
{
    dbg_labels[array_length(dbg_labels)] = { text: _text, x: _x, y: _y };
};

dbg_add_button = function(_id, _arg, _label, _x, _y, _w, _h)
{
    dbg_buttons[array_length(dbg_buttons)] = {
        id: _id, arg: _arg, label: _label,
        x1: _x, y1: _y, x2: _x + _w, y2: _y + _h
    };
};

// 敌人及其站位已经在战斗前的木桩配置界面确定。
// 战斗内调试面板只保留卡牌、生命和费用等测试辅助工具。

// 角色卡牌（点开全卡选择界面）、敌方血量、费用
dbg_add_label("角色卡牌", 486, 138);
dbg_add_button("picker", 1, "苏灵兮", 586, 118, 104, 40);
dbg_add_button("picker", 2, "尘", 696, 118, 104, 40);
dbg_add_button("picker", 3, "心羽", 806, 118, 104, 40);

dbg_add_label("敌方血量", 936, 138);
dbg_add_button("enemy_hp", -100, "-100", 1046, 118, 74, 40);
dbg_add_button("enemy_hp", -10, "-10", 1126, 118, 74, 40);
dbg_add_button("enemy_hp", 10, "+10", 1206, 118, 74, 40);
dbg_add_button("enemy_hp", 100, "+100", 1286, 118, 74, 40);

dbg_add_label("费用", 1386, 138);
dbg_add_button("energy", 1, "+1", 1446, 118, 74, 40);
dbg_add_button("energy", 5, "+5", 1526, 118, 74, 40);
dbg_add_button("energy_full", 0, "回满", 1606, 118, 74, 40);

// 第 4 行：我方血量
dbg_add_label("我方血量", 486, 184);
dbg_add_button("party_hp", -10, "-10", 586, 164, 74, 40);
dbg_add_button("party_hp", 10, "+10", 666, 164, 74, 40);
dbg_add_button("party_full", 0, "回满", 746, 164, 74, 40);

dbg_show_tip = function(_text)
{
    dbg_tip_text = _text;
    dbg_tip_timer = 150;
};

// 战斗已经胜利、停在奖励界面时：清掉奖励卡牌，回到玩家回合继续测试
dbg_resume_battle = function()
{
    battle_victory_pending = false;

    if (turn_state != "reward") return;

    for (var i = 0; i < array_length(reward_options); i++)
    {
        if (instance_exists(reward_options[i])) with (reward_options[i]) instance_destroy();
    }

    reward_options = [];
    turn_state = "player";
};

// 设置木桩 Boss：清掉场上所有敌人，换成一个不会行动的木桩
dbg_setup_dummy = function()
{
    dbg_resume_battle();

    for (var i = 0; i < array_length(enemies); i++)
    {
        if (instance_exists(enemies[i])) with (enemies[i]) instance_destroy();
    }

    enemies = [];
    enemies[0] = spawn_enemy(MonsterId.DUMMY, 0);

    // 木桩战不再按遭遇表进增援
    global.encounter = { start: [], reinf: [] };

    dbg_show_tip("已设置木桩Boss");
};

// 把前场敌人换成指定怪物
dbg_replace_front_enemy = function(_mid)
{
    dbg_resume_battle();

    var old_enemy = (array_length(enemies) > 0) ? enemies[0] : noone;
    var new_enemy = spawn_enemy(_mid, 0);

    enemies[0] = new_enemy;
    if (instance_exists(old_enemy)) with (old_enemy) instance_destroy();

    dbg_show_tip("前场敌人换成：" + monster_name(_mid));
};

// 角色全卡选择界面（类似发现，但一次显示该角色的所有牌，点哪张就获得哪张）
dbg_picker_active = false;
dbg_picker_cards = [];     // 临时生成的卡牌实例
dbg_picker_ids = [];       // 每张牌对应的编号
dbg_picker_owner = 0;      // 当前显示哪个角色的牌
dbg_picker_cols = 10;
dbg_picker_scale = 0.56;
dbg_picker_tip = "";
dbg_picker_tip_timer = 0;
dbg_char_names = ["", "苏灵兮", "尘", "心羽"];

dbg_picker_close_x1 = room_width * 0.42;
dbg_picker_close_y1 = room_height - 110;
dbg_picker_close_x2 = room_width * 0.58;
dbg_picker_close_y2 = room_height - 62;

// 关闭选择界面，销毁临时生成的卡牌
dbg_close_picker = function()
{
    for (var i = 0; i < array_length(dbg_picker_cards); i++)
    {
        if (instance_exists(dbg_picker_cards[i])) with (dbg_picker_cards[i]) instance_destroy();
    }

    dbg_picker_cards = [];
    dbg_picker_ids = [];
    dbg_picker_active = false;
};

// 打开角色 _num 的全卡选择界面；角色不在场时先让他上场
dbg_open_picker = function(_num)
{
    var who = variable_instance_get(id, "char_" + string(_num));

    if (instance_exists(who) && who.is_dead)
    {
        dbg_show_tip("该角色已阵亡，牌打不出来");
        return;
    }

    if (!instance_exists(who))
    {
        if (front_char == noone)
        {
            dbg_show_tip("我方已全灭，无法上场");
            return;
        }

        // 后场两个站位都有人就放不下了
        if (array_length(back_chars) >= 2)
        {
            dbg_show_tip("队伍已满，放不下新角色");
            return;
        }

        var char_objs = [obj_character_1, obj_character_2, obj_character_3];
        var slot = array_length(back_chars);
        var inst = instance_create_layer(back_slot_x[slot], back_slot_y[slot], "Instances", char_objs[_num - 1]);

        party_insts[array_length(party_insts)] = inst;
        back_chars[array_length(back_chars)] = inst;
        variable_instance_set(id, "char_" + string(_num), inst);
    }

    dbg_close_picker();

    var range = character_get_card_range(_num);

    for (var cn = range[0]; cn <= range[1]; cn++)
    {
        var card_obj = card_get_object(cn);
        if (card_obj == -1) continue;

        var c = card_spawn_from_entry(card_make_entry(card_obj), -1000, -1000);
        c.visible = false;
        dbg_picker_cards[array_length(dbg_picker_cards)] = c;
        dbg_picker_ids[array_length(dbg_picker_ids)] = cn;
    }

    dbg_picker_owner = _num;
    dbg_picker_tip = "";
    dbg_picker_tip_timer = 0;
    dbg_picker_active = true;
};

// 选择界面里第 _i 张牌的屏幕位置（每行居中）
dbg_picker_pos = function(_i)
{
    var total = array_length(dbg_picker_cards);
    var row = _i div dbg_picker_cols;
    var col = _i mod dbg_picker_cols;
    var row_n = min(dbg_picker_cols, total - row * dbg_picker_cols);
    var rows = ceil(total / dbg_picker_cols);

    var step_x = sprite_get_width(dbg_picker_cards[0].sprite_index) * dbg_picker_scale + 12;
    var step_y = sprite_get_height(dbg_picker_cards[0].sprite_index) * dbg_picker_scale + 12;

    return [
        room_width * 0.5 - (row_n - 1) * step_x * 0.5 + col * step_x,
        room_height * 0.5 - (rows - 1) * step_y * 0.5 + row * step_y
    ];
};

// 点中一张牌：这张牌进入手牌（手牌满了就进弃牌堆）；界面保持打开，可以继续点
dbg_pick_card = function(_i)
{
    var card_obj = card_get_object(dbg_picker_ids[_i]);
    if (card_obj == -1) return;

    var hand_full = (array_length(hand) >= max_hand_size);

    add_card_to_hand(card_obj, -1);
    check_merge();

    dbg_picker_tip = hand_full
        ? "手牌已满，这张牌进了弃牌堆"
        : "已加入手牌（" + string(array_length(hand)) + "/" + string(max_hand_size) + "）";
    dbg_picker_tip_timer = 150;
};

// 调整前场敌人的血量（最少保留 1 点，不会直接打死）
dbg_enemy_hp = function(_delta)
{
    if (array_length(enemies) == 0 || !instance_exists(enemies[0])) return;

    var e = enemies[0];

    if (_delta > 0)
    {
        e.hp += _delta;
        e.max_hp = max(e.max_hp, e.hp);
    }
    else
    {
        e.hp = max(1, e.hp + _delta);
    }
};

// 调整我方所有存活角色的血量（最少保留 1 点）
dbg_party_hp = function(_delta)
{
    for (var i = 0; i < array_length(party_insts); i++)
    {
        var c = party_insts[i];
        if (!char_is_alive(c)) continue;

        if (_delta > 0) c.hp = min(c.hp + _delta, c.max_hp);
        else c.hp = max(1, c.hp + _delta);
    }
};

// 面板按钮的统一入口
dbg_click = function(_b)
{
    switch (_b.id)
    {
        case "dummy":       dbg_setup_dummy(); break;
        case "monster":     dbg_replace_front_enemy(_b.arg); break;
        case "picker":      dbg_open_picker(_b.arg); break;
        case "enemy_hp":    dbg_enemy_hp(_b.arg); break;
        case "party_hp":    dbg_party_hp(_b.arg); break;
        case "energy":      energy += _b.arg; break;

        case "party_full":
            for (var i = 0; i < array_length(party_insts); i++)
            {
                if (char_is_alive(party_insts[i])) party_insts[i].hp = party_insts[i].max_hp;
            }
            break;

        case "energy_full":
            energy = max(energy, max_energy);
            break;
    }
};