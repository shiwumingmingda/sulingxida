
/// obj_hand_controller - Step

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// ---------------------------------
// 木桩调试面板：开关按钮 + 面板内按钮。
// 鼠标在面板上时屏蔽其它点击（dbg_ui_hover），避免误触收起手牌、选牌等操作。
// ---------------------------------
var dbg_ui_hover = false;

// ---------------------------------
// 木桩调试：角色全卡选择界面。打开时暂停其它操作，只处理点牌和关闭。
// ---------------------------------
if (dbg_picker_active)
{
    if (dbg_picker_tip_timer > 0) dbg_picker_tip_timer--;

    if (mouse_check_button_pressed(mb_left))
    {
        if (point_in_rectangle(mx, my, dbg_picker_close_x1, dbg_picker_close_y1, dbg_picker_close_x2, dbg_picker_close_y2))
        {
            dbg_close_picker();
        }
        else
        {
            for (var pk_i = 0; pk_i < array_length(dbg_picker_cards); pk_i++)
            {
                var pk_card = dbg_picker_cards[pk_i];
                if (!instance_exists(pk_card)) continue;

                var pk_pos = dbg_picker_pos(pk_i);
                var pk_hw = sprite_get_width(pk_card.sprite_index) * dbg_picker_scale * 0.5;
                var pk_hh = sprite_get_height(pk_card.sprite_index) * dbg_picker_scale * 0.5;

                if (abs(mx - pk_pos[0]) <= pk_hw && abs(my - pk_pos[1]) <= pk_hh)
                {
                    dbg_pick_card(pk_i);
                    break;
                }
            }
        }
    }

    exit;
}

if (variable_global_exists("dummy_mode") && global.dummy_mode)
{
if (dbg_tip_timer > 0) dbg_tip_timer--;

if (point_in_rectangle(mx, my, dbg_btn_x1, dbg_btn_y1, dbg_btn_x2, dbg_btn_y2))
{
    dbg_ui_hover = true;

    if (mouse_check_button_pressed(mb_left))
    {
        dbg_panel_open = !dbg_panel_open;
        dbg_tip_text = "";
    }
}
else if (dbg_panel_open
&& point_in_rectangle(mx, my, dbg_panel_x1, dbg_panel_y1, dbg_panel_x2, dbg_panel_y2))
{
    dbg_ui_hover = true;

    if (mouse_check_button_pressed(mb_left))
    {
        for (var dbg_i = 0; dbg_i < array_length(dbg_buttons); dbg_i++)
        {
            var dbg_b = dbg_buttons[dbg_i];

            if (point_in_rectangle(mx, my, dbg_b.x1, dbg_b.y1, dbg_b.x2, dbg_b.y2))
            {
                dbg_click(dbg_b);
                break;
            }
        }
    }
}
}

if (shuffle_fx_timer > 0) shuffle_fx_timer = max(0, shuffle_fx_timer - 1);

// 禁咒风暴的常驻环境时钟：每帧推进，保证风柱、狂风和落叶一直在动。
if (forbidden_storm_active)
{
    forbidden_storm_fx_time += 1;
    if (forbidden_storm_pulse > 0) forbidden_storm_pulse -= 1;
}

// ============================================================
// 屏幕震动更新
// ============================================================
if (screen_shake_timer > 0)
{
    screen_shake_timer = max(0, screen_shake_timer - 1);
    // 强度随时间衰减
    var shake_decay = clamp(screen_shake_timer / max(1, screen_shake_duration), 0, 1);
    screen_shake_offset_x = (random(2) - 1) * screen_shake_intensity * shake_decay;
    screen_shake_offset_y = (random(2) - 1) * screen_shake_intensity * shake_decay;
}
else
{
    screen_shake_offset_x = 0;
    screen_shake_offset_y = 0;
}

// 消耗牌燃烧动画独立计时；不再参与手牌布局、费用或抽牌上限。
for (var exhaust_i = array_length(exhaust_anims) - 1; exhaust_i >= 0; exhaust_i--)
{
    var exhaust_fx = exhaust_anims[exhaust_i];
    exhaust_fx.timer++;
    if (exhaust_fx.timer >= exhaust_fx.duration)
    {
        if (instance_exists(exhaust_fx.card)) with (exhaust_fx.card) instance_destroy();
        array_delete(exhaust_anims, exhaust_i, 1);
    }
    else exhaust_anims[exhaust_i] = exhaust_fx;
}

// ============================================================
// 粒子系统更新
// ============================================================
// 全屏界面打开时，主体特效、粒子、状态特效一起暂停：界面关闭后从原进度继续，
// 不会出现"主体继续播、尾迹已经没了"的情况。
var vfx_paused_now = discover_active || scry_active || discard_choice_active || pile_view_active
    || turn_state == "reward";

// 地面残留不进入 card_vfx，不参与出牌、倒计时和胜利等待。
if (!vfx_paused_now)
{
    for (var wi=array_length(su_guard_trails)-1;wi>=0;wi--)
    {
        var trail=su_guard_trails[wi];
        trail.age++;
        if (trail.age>=trail.life) array_delete(su_guard_trails,wi,1);
    }
    su_ward_hit=max(0,su_ward_hit-1);
    if (char_is_alive(char_1) && get_status(char_1,StatusType.LAVA_WARD)>0)
        su_ward_age++;
    else su_ward_age=-1;
    for (var gi=array_length(su_ground_fx)-1;gi>=0;gi--)
    {
        var patch_fx=su_ground_fx[gi];
        patch_fx.age++;
        if (patch_fx.age >= patch_fx.life) array_delete(su_ground_fx,gi,1);
    }
}
for (var vi = array_length(vfx_particles) - 1; vi >= 0; vi--)
{
    if (vfx_paused_now) break;

    var pp = vfx_particles[vi];
    pp.x += pp.vx;
    pp.y += pp.vy;
    
    // 应用重力/空气阻力
    if (pp.gravity != 0) pp.vy += pp.gravity;
    pp.vx *= 0.96; // 空气阻力
    pp.vy *= 0.96;
    
    pp.life -= 1;

    // 寿命结束或已经飞出画面的粒子直接清理，不再占用更新与绘制
    if (pp.life <= 0
        || pp.x < -120 || pp.x > room_width + 120
        || pp.y < -160 || pp.y > room_height + 160)
    {
        array_delete(vfx_particles, vi, 1);
    }
    else
    {
        vfx_particles[vi] = pp;
    }
}

// 持续状态使用独立时钟：不依赖 card_vfx 数组是否有临时特效，始终连续运动。
for (var state_vfx_i = array_length(state_card_vfx) - 1; state_vfx_i >= 0; state_vfx_i--)
{
    var state_fx = state_card_vfx[state_vfx_i];
    if (vfx_paused_now) break;
    if (!instance_exists(state_fx.owner))
    {
        array_delete(state_card_vfx, state_vfx_i, 1);
        continue;
    }
    state_fx.timer += 1;
    if (state_fx.pulse > 0) state_fx.pulse -= 1;
    state_card_vfx[state_vfx_i] = state_fx;
}

// 阅读：先完整播放翻书动画；动画结束后留出短暂停顿，再打开发现界面。
// Draw_64 中翻书动画持续 42 帧，额外等待 18 帧，避免动画与发现界面同帧出现。
if (!reading_flip_active && reading_flip_pending)
{
    reading_flip_active = true;
    reading_flip_timer = 0;
    reading_flip_owner = char_1;
    reading_flip_pending = false;
}
if (reading_flip_active)
{
    reading_flip_timer += 1;
    if (reading_flip_timer >= 60)
    {
        reading_flip_active = false;
        reading_flip_timer = 0;
        reading_flip_owner = noone;
        request_discover(reading_flip_pool, reading_flip_count, reading_flip_tag);
        reading_flip_pool = [];
        reading_flip_tag = "";
    }
}

// 发现队列：有必须先播完的演出时先等一等，演完再打开发现界面。
if (!discover_active && array_length(discover_queue) > 0 && vfx_blocking_frames() <= 0
    && !reading_flip_active && !four_starters_pending && !forbidden_discover_pending)
{
    var queued_discover = discover_queue[0];
    array_delete(discover_queue, 0, 1);
    start_discover(queued_discover.pool, queued_discover.count, queued_discover.tag);
}

// 四象：等待展开特效结束并留出短暂间隔后，才连续排入两次初始牌发现。
if (four_starters_pending)
{
    four_starters_timer = max(0, four_starters_timer - 1);
    if (four_starters_timer <= 0)
    {
        four_starters_pending = false;
        request_discover(four_starters_pool, four_starters_count);
        request_discover(four_starters_pool, four_starters_count);
        four_starters_pool = [];
    }
}

// 卡牌特效独立计时，即使发现或查看牌堆界面打开也能自然播放完毕。
for (var vfx_update_index = array_length(card_vfx) - 1; vfx_update_index >= 0; vfx_update_index--)
{
    var active_vfx = card_vfx[vfx_update_index];

    // 被全屏界面（发现、占卜、拾愿、牌堆浏览、奖励）遮挡时暂停计时：
    // 界面关闭后从当前进度继续播放，避免演出在界面背后被消耗掉。
    if (vfx_paused_now)
    {
        break;
    }

    active_vfx.timer += 1;
    if (active_vfx.kind=="wind_wall" || active_vfx.kind=="lava_ward")
    {
        var ward_owner=active_vfx.target;
        if (instance_exists(ward_owner))
        {
            active_vfx.tx=ward_owner.x;
            active_vfx.ty=ward_owner.y;
            if (active_vfx.timer==1 && active_vfx.kind=="lava_ward") su_ward_age=1;
            if (active_vfx.timer==active_vfx.duration && active_vfx.kind=="wind_wall")
                array_push(su_guard_trails,{kind:"leaf",age:0,life:round(2*game_get_speed(gamespeed_fps)),
                    sx:ward_owner.x,sy:ward_owner.y,rw:clamp(ward_owner.sprite_width*0.39,48,117),
                    rh:clamp(ward_owner.sprite_height*0.5,80,205)});
        }
    }
    if ((active_vfx.kind=="frost_fall" || (active_vfx.kind=="fireball" && active_vfx.merge_level>=2))
        && active_vfx.timer==active_vfx.contact)
    {
        var ice_patch=active_vfx.kind=="frost_fall";
        var ground_y=min(room_height-285,active_vfx.ground_y);
        // 同一落点的旧残留渐隐，避免连续施法叠得过亮。
        for (var gi=0;gi<array_length(su_ground_fx);gi++)
        {
            var old_patch=su_ground_fx[gi];
            if (old_patch.ice==ice_patch && old_patch.age>22
                && point_distance(old_patch.cx,old_patch.gy,active_vfx.tx,ground_y)<48)
                old_patch.life=min(old_patch.life,old_patch.age+45);
        }
        array_push(su_ground_fx,{ice:ice_patch,age:0,life:22+round(game_get_speed(gamespeed_fps)*3.8),
            cx:active_vfx.tx,cy:active_vfx.ty,gy:ground_y,phase:active_vfx.phase,tier:active_vfx.merge_level});
    }

    if (active_vfx.kind == "frost_chain" && instance_exists(active_vfx.target))
    {
        var shake_fade = (active_vfx.timer < 42) ? 1 : max(0, 1 - (active_vfx.timer - 42) / 16);
        active_vfx.target.image_angle = active_vfx.target_angle
            + sin(active_vfx.timer * 2.9) * 4.5 * shake_fade;
    }

    // ============================================================
    // 特效关键时机：发射粒子（加强版！）
    // ============================================================
    var fx_t = clamp(active_vfx.timer / active_vfx.duration, 0, 1);
    
    // scr_fx 里的演出：在各自的高潮帧补一层发光粒子（都是无伤害的技能，不震屏）
    if (active_vfx.kind == "focus_aura" || active_vfx.kind == "spell_echo"
    || active_vfx.kind == "card_retain" || active_vfx.kind == "starter_rush"
    || active_vfx.kind == "countdown_magic" || active_vfx.kind == "feast_of_magic"
    || active_vfx.kind == "homeward_flame" || active_vfx.kind == "candle_flame"
    || active_vfx.kind == "element_ember" || active_vfx.kind == "star_spark"
    || active_vfx.kind == "star_orbit" || active_vfx.kind == "leisure_discard"
    || active_vfx.kind == "friendship_oath")
    {
        var peak_ratio = 0.6;
        var peak_col = make_color_rgb(170, 210, 255);
        var peak_count = 14;
        var peak_x = active_vfx.tx;
        var peak_y = active_vfx.ty - 30;

        switch (active_vfx.kind)
        {
            case "focus_aura":      peak_ratio = 0.45; peak_col = make_color_rgb(150, 210, 255); peak_count = 16; break;
            case "spell_echo":      peak_ratio = 0.62; peak_col = make_color_rgb(190, 150, 255); peak_count = 18; break;
            case "card_retain":     peak_ratio = 0.58; peak_col = make_color_rgb(255, 220, 140); peak_count = 16; break;
            case "starter_rush":    peak_ratio = 0.62; peak_col = make_color_rgb(255, 200, 120); peak_count = 24; break;
            case "countdown_magic": peak_ratio = 0.72; peak_col = make_color_rgb(190, 150, 255); peak_count = 16; break;
            case "feast_of_magic":  peak_ratio = 0.50; peak_col = make_color_rgb(140, 240, 170); peak_count = 20; break;
            case "homeward_flame":  peak_ratio = 0.72; peak_col = make_color_rgb(255, 170, 80); peak_count = 16;
                                    peak_x = room_width * 0.5; peak_y = room_height - 150; break;
            case "candle_flame":    peak_ratio = 0.35; peak_col = make_color_rgb(140, 200, 255); peak_count = 16; break;
            case "element_ember":   peak_ratio = 0.25; peak_col = make_color_rgb(255, 160, 80); peak_count = 18; break;
            case "star_spark":      peak_ratio = 0.50; peak_col = make_color_rgb(255, 210, 120); peak_count = 16; break;
            case "star_orbit":      peak_ratio = 0.55; peak_col = make_color_rgb(140, 225, 255); peak_count = 16; break;
            case "leisure_discard": peak_ratio = 0.78; peak_col = make_color_rgb(130, 235, 220); peak_count = 16; break;
            case "friendship_oath": peak_ratio = 0.55; peak_col = make_color_rgb(255, 160, 190); peak_count = 20; break;
        }

        if (active_vfx.timer == floor(active_vfx.duration * peak_ratio))
        {
            vfx_burst_glow(peak_x, peak_y, peak_count, peak_col);
        }
    }
    // ============================================================
    // 尘的演出粒子：按动作与视觉结构分类，命中时刻统一读 chen_hit_time()
    //   1 陨星余烬   2 星盘轨道   3 星链点亮   4 星云扩散
    //   5 星爆       6 收束压印   7 斩击       8 贯穿
    //   9 上升       10 光柱垂落  11 护盾环绕  12 散射
    //   13 地面浮尘  14 牌影伴随  15 斜落星屑  0 不加粒子（自带描写的演出）
    // ============================================================
    if (string_pos("chen_", active_vfx.kind) > 0)
    {
        var chen_mode = 4;
        var chen_col = make_color_rgb(150, 210, 255);

        switch (active_vfx.kind)
        {
            // ---- 1 陨星：飞行段沿途灼亮余烬 ----
            case "chen_comet": case "chen_falling_star": case "chen_star_rain": case "chen_star_needle":
                chen_mode = 1;
                chen_col = make_color_rgb(255, 190, 120);
                break;

            // ---- 2 星盘：绕施法者缓慢旋转的星屑 ----
            case "chen_star_sense": case "chen_constellation": case "chen_star_orbit": case "chen_swift_star":
                chen_mode = 2;
                break;

            // ---- 3 星链：沿连线逐颗点亮 ----
            case "chen_same_path": case "chen_star_pull": case "chen_star_chain":
            case "chen_milky_way": case "chen_star_letter": case "chen_star_gift":
            case "chen_share_dust": case "chen_sparse_star":
                chen_mode = 3;
                break;

            // ---- 5 星爆：只有超新星用爆炸 + 碎冰 ----
            case "chen_supernova":
                chen_mode = 5;
                chen_col = make_color_rgb(255, 226, 170);
                break;

            // ---- 6 收束压印：印记压下、星被掐灭 ----
            case "chen_star_seal": case "chen_star_extinguish":
                chen_mode = 6;
                chen_col = make_color_rgb(170, 150, 255);
                break;

            // ---- 7 斩击：月牙斩、爪痕 ----
            case "chen_moon_pull": case "chen_white_tiger":
                chen_mode = 7;
                chen_col = make_color_rgb(220, 240, 255);
                break;

            // ---- 8 贯穿：星枪、光枪、光矢 ----
            case "chen_star_beam": case "chen_dipper_strike": case "chen_bow":
                chen_mode = 8;
                chen_col = make_color_rgb(255, 214, 130);
                break;

            // ---- 9 上升：台阶、祈愿、书页、明日 ----
            case "chen_walk_sky": case "chen_wish_star": case "chen_first_page":
            case "chen_tomorrow": case "chen_million_wishes": case "chen_assist_star":
            case "chen_pretty": case "chen_star_dots":
                chen_mode = 9;
                chen_col = make_color_rgb(255, 220, 150);
                break;

            // ---- 10 光柱垂落：极星、客星、星垂、沐浴 ----
            case "chen_polar_star": case "chen_guest_star": case "chen_star_descend": case "chen_star_bath":
                chen_mode = 10;
                break;

            // ---- 11 护盾环绕：护甲星盾贴身环绕 ----
            case "chen_star_shield":
                chen_mode = 11;
                break;

            // ---- 12 散射：星屑散弹的扇形迸发 ----
            case "chen_scatter":
                chen_mode = 12;
                chen_col = make_color_rgb(255, 220, 150);
                break;

            // ---- 13 地面浮尘：脚下缓缓升起的星尘 ----
            case "chen_grand_opening": case "chen_dawn": case "chen_galaxy":
            case "chen_showmanship": case "chen_cheer":
                chen_mode = 13;
                chen_col = make_color_rgb(255, 220, 150);
                break;

            // ---- 14 牌影伴随：牌影周围的横向漂移光点 ----
            case "chen_divide": case "chen_self_mark": case "chen_swap_deck": case "chen_voyage":
                chen_mode = 14;
                break;

            // ---- 15 斜落星屑：从高处斜落的小星屑 ----
            case "chen_pleiades": case "chen_night_river":
                chen_mode = 15;
                break;

            // ---- 0 不加粒子：连携点缀自己已经画完整 ----
            case "chen_link_accent":
                chen_mode = 0;
                break;

            default:
                chen_mode = 4;
                break;
        }

        // 单个演出的粒子数量上限
        if (!variable_struct_exists(active_vfx, "emitted")) active_vfx.emitted = 0;
        var chen_can_emit = active_vfx.emitted < 54;

        var chen_prog = clamp(active_vfx.timer / active_vfx.duration, 0, 1);
        var chen_hit_at = chen_hit_time(active_vfx.kind);
        var chen_hit_now = (chen_hit_at >= 0
            && active_vfx.timer == floor(active_vfx.duration * chen_hit_at));
        var chen_sx = active_vfx.sx;
        var chen_sy = active_vfx.sy;
        var chen_tx = active_vfx.tx;
        var chen_ty = active_vfx.ty;

        switch (chen_mode)
        {
            case 0:
                break;

            case 1:
            {
                // 陨星：星如雨是多颗分批命中，所以整段都撒余烬、不做单次命中爆发
                var rain_all = (active_vfx.kind == "chen_star_rain");
                var fly_end = rain_all ? 0.95 : max(0.2, chen_hit_at);

                if (chen_can_emit && chen_prog < fly_end && active_vfx.timer mod 2 == 0)
                {
                    var ember_u = rain_all ? frac(chen_prog * 3 + active_vfx.timer * 0.013)
                        : clamp(chen_prog / fly_end, 0, 1);
                    vfx_spawn_particle(lerp(chen_sx, chen_tx, ember_u),
                        lerp(chen_sy, chen_ty, ember_u) - 30,
                        random_range(-1.4, 1.4), random_range(-2.6, -0.6),
                        random_range(8, 16), random_range(2, 4), "fire", random(3), 0.02, 1);
                    active_vfx.emitted += 1;
                }

                if (!rain_all && chen_hit_now)
                {
                    for (var eb = 0; eb < 14; eb++)
                        vfx_spawn_particle(chen_tx + random_range(-24, 24), chen_ty - 20,
                            random_range(-2.5, 2.5), random_range(-4.5, -1),
                            random_range(14, 26), random_range(2, 5), "fire", random(3), 0.03, 2);
                }
            }
            break;

            case 2:
                // 星盘：绕施法者缓慢旋转的星屑轨道
                if (chen_can_emit && active_vfx.timer mod 6 == 0)
                {
                    var orbit_a = floor(active_vfx.timer / 6) * 47 + active_vfx.timer * 1.8;
                    var orbit_r = 90 + (active_vfx.timer mod 3) * 40;
                    vfx_spawn_particle(chen_sx + lengthdir_x(orbit_r, orbit_a),
                        chen_sy - 70 + lengthdir_y(orbit_r * 0.35, orbit_a),
                        lengthdir_x(0.35, orbit_a + 90), lengthdir_y(0.12, orbit_a + 90),
                        random_range(46, 70), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 3:
                // 星链：沿连线逐颗点亮
                if (chen_can_emit && active_vfx.timer mod 5 == 0)
                {
                    var chain_u = clamp(floor(active_vfx.timer / 5) / 9, 0, 1);
                    vfx_spawn_particle(lerp(chen_sx, chen_tx, chain_u),
                        lerp(chen_sy, chen_ty, chain_u) - 70,
                        0, -0.25, random_range(34, 52), random_range(3, 5), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 4:
                // 星云：缓慢扩散、聚集的星尘
                if (chen_can_emit && active_vfx.timer mod 7 == 0)
                {
                    var neb_a = active_vfx.timer * 3.1;
                    var neb_r = 40 + (active_vfx.timer mod 5) * 30;
                    vfx_spawn_particle(chen_tx + lengthdir_x(neb_r, neb_a),
                        chen_ty - 60 + lengthdir_y(neb_r * 0.5, neb_a),
                        lengthdir_x(0.3, neb_a), lengthdir_y(0.18, neb_a),
                        random_range(60, 90), random_range(2, 5), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 5:
                // 星爆：高潮瞬间向外扩张的冲击与碎冰（关键演出，优先级最高）
                if (chen_hit_now)
                {
                    for (var bb = 0; bb < 26; bb++)
                    {
                        var ba = random(360);
                        var bs = random_range(2.5, 9);
                        vfx_spawn_particle(chen_tx, chen_ty - 20, lengthdir_x(bs, ba), lengthdir_y(bs, ba),
                            random_range(18, 40), random_range(3, 8), "glow", chen_col, -0.02, 3);
                    }
                    for (var bi = 0; bi < 12; bi++)
                    {
                        var ia = random(360);
                        var ispd = random_range(1.5, 5);
                        vfx_spawn_particle(chen_tx, chen_ty - 20, lengthdir_x(ispd, ia), lengthdir_y(ispd, ia),
                            random_range(22, 42), random_range(2, 6), "ice", c_white, 0, 3);
                    }
                }
                break;

            case 6:
                // 收束压印：一圈光点向内收拢到印记上
                if (chen_hit_now)
                {
                    for (var cv = 0; cv < 22; cv++)
                    {
                        var ca = cv * (360 / 22);
                        var cr = random_range(110, 150);
                        vfx_spawn_particle(chen_tx + lengthdir_x(cr, ca),
                            chen_ty - 40 + lengthdir_y(cr * 0.5, ca),
                            -lengthdir_x(cr / 22, ca), -lengthdir_y(cr * 0.5 / 22, ca),
                            random_range(18, 26), random_range(3, 5), "glow", chen_col, 0, 2);
                    }
                }
                break;

            case 7:
                // 斩击：沿刀路飞散的光屑
                if (chen_hit_now)
                {
                    var slash_dir = (active_vfx.kind == "chen_white_tiger") ? 40 : -35;
                    for (var sl = 0; sl < 20; sl++)
                    {
                        var su = sl / 19;
                        vfx_spawn_particle(chen_tx - 120 + su * 240, chen_ty - 110 + su * 190,
                            lengthdir_x(3.5, slash_dir), lengthdir_y(3.5, slash_dir),
                            random_range(14, 24), random_range(2, 5), "glow", chen_col, 0, 2);
                    }
                }
                break;

            case 8:
                // 贯穿：沿弹道前冲的光屑
                if (chen_hit_now)
                {
                    var pdir = point_direction(chen_sx, chen_sy, chen_tx, chen_ty);
                    for (var pc = 0; pc < 22; pc++)
                    {
                        var pu = pc / 21;
                        vfx_spawn_particle(lerp(chen_sx, chen_tx, pu) + random_range(-6, 6),
                            lerp(chen_sy - 60, chen_ty - 20, pu) + random_range(-6, 6),
                            lengthdir_x(random_range(4, 8), pdir), lengthdir_y(random_range(4, 8), pdir),
                            random_range(12, 22), random_range(2, 5), "glow", chen_col, 0, 2);
                    }
                }
                break;

            case 9:
                // 上升：自下而上缓缓升起的光点
                if (chen_can_emit && active_vfx.timer mod 6 == 0)
                {
                    vfx_spawn_particle(chen_tx + random_range(-70, 70), chen_ty + 40,
                        random_range(-0.3, 0.3), random_range(-1.8, -0.9),
                        random_range(50, 80), random_range(2, 5), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 10:
                // 光柱垂落：自上而下垂落的光点，高潮时小幅溅开
                if (chen_can_emit && active_vfx.timer mod 5 == 0)
                {
                    vfx_spawn_particle(chen_tx + random_range(-40, 40), chen_ty - 320,
                        0, random_range(3.5, 6), random_range(34, 54), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                if (chen_hit_now)
                {
                    for (var dp = 0; dp < 14; dp++)
                    {
                        var da = random(360);
                        vfx_spawn_particle(chen_tx, chen_ty - 10,
                            lengthdir_x(random_range(1, 3.5), da),
                            lengthdir_y(random_range(1, 3.5), da) - 1,
                            random_range(16, 28), random_range(2, 5), "glow", chen_col, -0.02, 2);
                    }
                }
                break;

            case 11:
                // 护盾环绕：贴身一圈缓慢环绕的光点
                if (chen_can_emit && active_vfx.timer mod 6 == 0)
                {
                    var sh_a = floor(active_vfx.timer / 6) * 53 + active_vfx.timer * 1.2;
                    vfx_spawn_particle(chen_tx + lengthdir_x(58, sh_a),
                        chen_ty - 60 + lengthdir_y(58 * 0.9, sh_a),
                        lengthdir_x(0.4, sh_a + 90), lengthdir_y(0.4, sh_a + 90),
                        random_range(40, 60), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 12:
                // 散射：自施法者向目标方向扇形迸发
                if (chen_can_emit && active_vfx.timer mod 4 == 0 && chen_prog < 0.6)
                {
                    var sc_dir = point_direction(chen_sx, chen_sy - 60, chen_tx, chen_ty - 20)
                        + random_range(-32, 32);
                    vfx_spawn_particle(chen_sx + 30, chen_sy - 60,
                        lengthdir_x(random_range(3, 6), sc_dir), lengthdir_y(random_range(3, 6), sc_dir),
                        random_range(12, 22), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 13:
                // 地面浮尘：脚下缓缓升起的星尘
                if (chen_can_emit && active_vfx.timer mod 6 == 0)
                {
                    vfx_spawn_particle(chen_sx + random_range(-110, 110), chen_sy + 130,
                        random_range(-0.2, 0.2), random_range(-1.1, -0.5),
                        random_range(56, 86), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 14:
                // 牌影伴随：牌影附近横向漂移的光点
                if (chen_can_emit && active_vfx.timer mod 6 == 0)
                {
                    var cd = (floor(active_vfx.timer / 6) mod 2 == 0) ? 1 : -1;
                    vfx_spawn_particle(chen_sx + random_range(-60, 60), chen_sy - 110,
                        cd * random_range(0.4, 1.1), random_range(-0.3, 0.2),
                        random_range(44, 66), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;

            case 15:
                // 斜落星屑：从高处斜落的小星屑
                if (chen_can_emit && active_vfx.timer mod 4 == 0)
                {
                    vfx_spawn_particle(chen_tx + random_range(-90, 60), chen_ty - 330,
                        random_range(1.2, 2.4), random_range(3.5, 6),
                        random_range(30, 48), random_range(2, 4), "glow", chen_col, 0, 1);
                    active_vfx.emitted += 1;
                }
                break;
        }

        card_vfx[vfx_update_index] = active_vfx;
    }
    // 引燃（小火球）
    if (active_vfx.kind == "ignite")
    {
        if (fx_t < 0.6 && active_vfx.timer mod 2 == 0)
        {
            var i_x = lerp(active_vfx.sx, active_vfx.tx, fx_t / 0.6);
            var i_y = lerp(active_vfx.sy, active_vfx.ty, fx_t / 0.6);
            vfx_burst_fire(i_x, i_y, 2, 0.5);
        }
        if (active_vfx.timer == floor(active_vfx.duration * 0.62))
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 22, "fire");
        }
    }
    
    // 火凝·连珠：每颗小球命中时爆炸
    if (active_vfx.kind == "fireball_volley")
    {
        if (active_vfx.timer mod 4 == 0 && fx_t > 0.6)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 10, "fire");
        }
    }

    // 火球·扩散：熔核爆开时地面火星四散
    if (active_vfx.kind == "fireball_aoe")
    {
        var aoe_hit_frame = floor(active_vfx.duration * 0.28);
        if (active_vfx.timer == aoe_hit_frame)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 30, "fire");
            vfx_burst_glow(active_vfx.tx, active_vfx.ty, 16, c_orange);
            vfx_burst_fire(active_vfx.tx, active_vfx.ty + 26, 10, 1.2);
            vfx_do_screen_shake(9, 12);
        }
        if (active_vfx.timer == aoe_hit_frame + 6)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 14, "fire");
        }
    }

    // 地岳·镇垒：石脊拔起扬尘（无伤害技能，不震屏）
    if (active_vfx.kind == "rock_bastion")
    {
        var bastion_dust_frame = floor(active_vfx.duration * 0.22);
        var bastion_land_frame = floor(active_vfx.duration * 0.45);
        if (active_vfx.timer == bastion_dust_frame)
        {
            for (var bastion_pi = 0; bastion_pi < 3; bastion_pi++)
            {
                var bastion_px = active_vfx.tx + (bastion_pi - 1) * 44;
                vfx_burst_explosion(bastion_px, active_vfx.ty + 34, 8, "rock");
                vfx_burst_glow(bastion_px, active_vfx.ty + 30, 4, make_color_rgb(220, 190, 130));
            }
        }
        if (active_vfx.timer == bastion_land_frame)
        {
            vfx_burst_glow(active_vfx.tx, active_vfx.ty + 30, 12, make_color_rgb(240, 205, 130));
        }
    }

    // 炎息：飞行拖尾、命中核爆与蘑菇云升腾的火星
    if (active_vfx.kind == "forbidden_solar_breath")
    {
        var solar_duration = max(1, active_vfx.duration);
        var solar_charge_end = floor(solar_duration * 0.12);
        var solar_hit_frame = floor(solar_duration * 0.56);
        var solar_cloud_start = floor(solar_duration * 0.60);

        // 蓄力：旋涡不断吸聚火星
        if (active_vfx.timer < solar_charge_end && active_vfx.timer mod 3 == 0)
        {
            vfx_burst_glow(active_vfx.sx, active_vfx.sy, 2, make_color_rgb(255, 158, 56));
        }

        // 飞行：日核一路拖出火焰
        if (active_vfx.timer >= solar_charge_end && active_vfx.timer < solar_hit_frame)
        {
            var solar_u = (active_vfx.timer - solar_charge_end) / max(1, solar_hit_frame - solar_charge_end);
            var solar_ease = 1 - power(1 - solar_u, 2);
            var solar_x = lerp(active_vfx.sx, active_vfx.tx, solar_ease);
            var solar_y = lerp(active_vfx.sy, active_vfx.ty, solar_ease);
            vfx_burst_fire(solar_x, solar_y, 5, 1.6 + solar_u);
            if (active_vfx.timer mod 3 == 0)
                vfx_burst_glow(solar_x, solar_y, 2, make_color_rgb(255, 168, 70));
        }

        // 命中：整屏震动 + 核爆火星
        if (active_vfx.timer == solar_hit_frame)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 110, "fire");
            vfx_burst_glow(active_vfx.tx, active_vfx.ty, 55, c_yellow);
            vfx_do_screen_shake(34, 26);
        }
        if (active_vfx.timer == solar_hit_frame + 4)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 60, "fire");
            vfx_do_screen_shake(20, 20);
        }
        if (active_vfx.timer == solar_hit_frame + 9)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 34, "fire");
            vfx_do_screen_shake(11, 14);
        }

        // 蘑菇云升腾：火星与余辉从云体向上飘，并向画面两侧扩散
        if (active_vfx.timer >= solar_cloud_start && active_vfx.timer < solar_duration)
        {
            var solar_cloud_p = (active_vfx.timer - solar_cloud_start) / max(1, solar_duration - solar_cloud_start);
            if (active_vfx.timer mod 2 == 0)
            {
                vfx_burst_fire(active_vfx.tx + random_range(-360, 360),
                    active_vfx.ty + random_range(-160, 60), 3, 1.2 + solar_cloud_p * 1.8);
            }
            if (active_vfx.timer mod 4 == 0)
            {
                vfx_burst_glow(active_vfx.tx + random_range(-320, 320),
                    active_vfx.ty + random_range(-120, 50), 2, make_color_rgb(255, 146, 48));
            }
        }
    }

    // 寒灾：三段阵风扫场、冰脊扎地的震动与冰屑
    if (active_vfx.kind == "forbidden_blizzard")
    {
        var blizzard_duration = max(1, active_vfx.duration);
        var blizzard_gust_1 = floor(blizzard_duration * 0.30);
        var blizzard_gust_2 = floor(blizzard_duration * 0.53);
        var blizzard_gust_3 = floor(blizzard_duration * 0.74);
        var blizzard_ice_frame = floor(blizzard_duration * 0.34);

        // 阵风前沿扑过来时，屏幕跟着抖一下
        if (active_vfx.timer == blizzard_gust_1) vfx_do_screen_shake(7, 10);
        if (active_vfx.timer == blizzard_gust_2) vfx_do_screen_shake(9, 12);
        if (active_vfx.timer == blizzard_gust_3) vfx_do_screen_shake(12, 16);

        // 冰脊拔起：重震 + 沿地面炸开冰屑
        if (active_vfx.timer == blizzard_ice_frame)
        {
            vfx_do_screen_shake(14, 18);
            for (var blizzard_ice_i = 0; blizzard_ice_i < 11; blizzard_ice_i++)
            {
                vfx_burst_ice(room_width * (blizzard_ice_i + 0.5) / 11, room_height * 0.94, 8);
            }
        }

        // 三次阵风期间持续扫出风刃雪流
        var blizzard_blowing = false;
        if (active_vfx.timer >= blizzard_gust_1 - 6 && active_vfx.timer < blizzard_gust_1 + 26) blizzard_blowing = true;
        if (active_vfx.timer >= blizzard_gust_2 - 6 && active_vfx.timer < blizzard_gust_2 + 26) blizzard_blowing = true;
        if (active_vfx.timer >= blizzard_gust_3 - 6 && active_vfx.timer < blizzard_gust_3 + 30) blizzard_blowing = true;

        if (blizzard_blowing && active_vfx.timer mod 2 == 0)
        {
            vfx_burst_wind(random_range(0, room_width * 0.55),
                random_range(room_height * 0.18, room_height * 0.86), 4, 16, 5);
        }

        // 白雾已经铺到接近全白时才切换背景，硬切被白雾盖住
        if (!active_vfx.bg_switched && active_vfx.timer >= floor(blizzard_duration * 0.92))
        {
            apply_blizzard_background();
            active_vfx.bg_switched = true;
        }
    }
    
    // 明日视界：星点汇聚的微光
    if (active_vfx.kind == "tomorrow_vision")
    {
        if (active_vfx.timer mod 6 == 0)
        {
            vfx_burst_glow(active_vfx.tx + random_range(-90, 90),
                active_vfx.ty - 30 + random_range(-60, 30), 3, make_color_rgb(170, 205, 255));
        }
    }

    // 风刃抽取：风羽飞入时的风丝
    if (active_vfx.kind == "wind_draw")
    {
        if (fx_t < 0.8 && active_vfx.timer mod 3 == 0)
        {
            var wind_draw_x = lerp(room_width * 0.12, active_vfx.tx, fx_t);
            var wind_draw_y = lerp(room_height * 0.88, active_vfx.ty - 18, fx_t);
            var wind_draw_dir = point_direction(wind_draw_x, wind_draw_y, active_vfx.tx, active_vfx.ty - 18);
            vfx_burst_wind(wind_draw_x, wind_draw_y, 3, wind_draw_dir, 4);
        }
        if (active_vfx.timer == floor(active_vfx.duration * 0.86))
        {
            vfx_burst_wind(active_vfx.tx, active_vfx.ty - 18, 18, 0, 6);
        }
    }

    // 超级火球（终极加强！+ 合成火球分步演出）
    if (active_vfx.kind == "super_fireball")
    {
        var sf_duration = active_vfx.duration;
        var sf_t = active_vfx.timer;

        // ===== 合成火球的分步演出 =====
        // Phase 1 (0-10帧): 手牌火球从手牌区域飞出
        // Phase 2 (8-16帧): 抽/弃牌堆火球飞来
        // Phase 3 (16-28帧): 所有火球在苏灵兮头顶环绕旋转
        // Phase 4 (28-42帧): 火球飞向聚点（苏灵兮身前）燃烧
        // Phase 5 (42-54帧): 聚点剧烈燃烧膨胀
        // Phase 6 (54+帧): 超级火球飞向敌人
        if (merge_fire_info != noone && variable_struct_exists(merge_fire_info, "active") && merge_fire_info.active)
        {
            var inf = merge_fire_info;
            var gather_x = active_vfx.sx;
            var gather_y = active_vfx.sy;
            var char_head_y = gather_y - 70;
            var max_fire_show = 6;

            // ★★★ 每帧动态查 hand 数组找火球 ★★★
            var live_fire_cards_step = [];
            for (var lfcs = 0; lfcs < array_length(obj_hand_controller.hand); lfcs++)
            {
                var lcs = obj_hand_controller.hand[lfcs];
                if (instance_exists(lcs) && lcs.card_id == 1)
                    live_fire_cards_step[array_length(live_fire_cards_step)] = lcs;
            }
            var hand_alive_step = !variable_struct_exists(inf, "hand_removed") || !inf.hand_removed;
            hand_alive_step = hand_alive_step && array_length(live_fire_cards_step) > 0;

            // Phase 1: 手牌火球从真实卡牌位置飞出 (0-10帧)
            if (sf_t < merge_fire_timing.hand_end)
            {
                var hand_show = min(inf.hand_count, max_fire_show);
                for (var hi = 0; hi < hand_show; hi++)
                {
                    var h_sx, h_sy;
                    if (hand_alive_step && hi < array_length(live_fire_cards_step))
                    {
                        h_sx = live_fire_cards_step[hi].x;
                        h_sy = live_fire_cards_step[hi].y;
                    }
                    else
                    {
                        h_sx = gather_x; h_sy = gather_y - 120;
                    }
                    var h_u = sf_t / merge_fire_timing.hand_end;
                    var h_x = lerp(h_sx, h_sx + 20, h_u);
                    var h_y = lerp(h_sy, h_sy - 50, h_u);
                    if (sf_t mod 2 == 0) vfx_burst_fire(h_x, h_y, 2, 0.6);
                }
            }

            // Phase 2: 抽/弃牌堆火球飞来 (8-16帧)
            if (sf_t >= merge_fire_timing.deck_start && sf_t < merge_fire_timing.deck_end)
            {
                var deck_show = min(inf.deck_count, max_fire_show);
                for (var di = 0; di < deck_show; di++)
                {
                    var d_start_x = 100 + di * 24;
                    var d_start_y = 200;
                    var d_u = clamp((sf_t - merge_fire_timing.deck_start) / (merge_fire_timing.deck_end - merge_fire_timing.deck_start), 0, 1);
                    var d_x = lerp(d_start_x, d_start_x + 40, d_u);
                    var d_y = lerp(d_start_y, d_start_y + 30, d_u);
                    if (sf_t mod 2 == 0) vfx_burst_fire(d_x, d_y, 1, 0.5);
                }
                var dc_show = min(inf.discard_count, max_fire_show);
                for (var dci = 0; dci < dc_show; dci++)
                {
                    var dc_start_x = room_width - 100 - dci * 24;
                    var dc_start_y = 200;
                    var dc_u = clamp((sf_t - merge_fire_timing.deck_start - 1) / (merge_fire_timing.deck_end - merge_fire_timing.deck_start - 1), 0, 1);
                    var dc_x = lerp(dc_start_x, dc_start_x - 40, dc_u);
                    var dc_y = lerp(dc_start_y, dc_start_y + 30, dc_u);
                    if (sf_t mod 2 == 1) vfx_burst_fire(dc_x, dc_y, 1, 0.5);
                }
            }

            // Phase 3: 所有火球在苏灵兮头顶环绕旋转 (16-28帧)
            if (sf_t >= merge_fire_timing.orbit_start && sf_t < merge_fire_timing.orbit_end)
            {
                var total_show = min(inf.total, max_fire_show);
                var orbit_t = (sf_t - merge_fire_timing.orbit_start) / (merge_fire_timing.orbit_end - merge_fire_timing.orbit_start);  // 0→1
                var orbit_speed = 8 * 3.14159265;  // 转 4 圈
                var orbit_radius = 260 + sin(orbit_t * 3.14159265) * 18;  // 大范围椭圆环绕，半径超过原来的4倍
                for (var oi = 0; oi < total_show; oi++)
                {
                    var orbit_a = oi * (2 * 3.14159265 / total_show) + orbit_speed * orbit_t;
                    var ox = gather_x + lengthdir_x(orbit_radius, orbit_a * 180 / 3.14159265);
                    var oy = char_head_y + lengthdir_y(orbit_radius * 0.45, orbit_a * 180 / 3.14159265);
                    if (sf_t mod 2 == oi mod 2) vfx_burst_fire(ox, oy, 2, 0.6);
                    if (sf_t mod 3 == 0) vfx_burst_glow(ox, oy, 1, c_orange);
                }
            }

            // Phase 4: 火球从环绕位置飞向聚点，一边飞一边燃烧 (28-42帧)
            if (sf_t >= merge_fire_timing.orbit_end && sf_t < merge_fire_timing.gather_burst_start)
            {
                var total_show2 = min(inf.total, max_fire_show);
                var fly_t = (sf_t - merge_fire_timing.orbit_end) / (merge_fire_timing.gather_burst_start - merge_fire_timing.orbit_end);  // 0→1
                // 所有火球先环绕最后一点然后一起飞向聚点
                var fly_speed = 4 * 3.14159265;
                for (var fi = 0; fi < total_show2; fi++)
                {
                    var final_a = fi * (2 * 3.14159265 / total_show2) + fly_speed * fly_t;
                    // 位置：环绕点 → 聚点
                    var orbit_x = gather_x + lengthdir_x(260, final_a * 180 / 3.14159265);
                    var orbit_y = char_head_y + lengthdir_y(130, final_a * 180 / 3.14159265);
                    var fx2 = lerp(orbit_x, gather_x, 1 - power(1 - fly_t, 2));
                    var fy2 = lerp(orbit_y, gather_y, 1 - power(1 - fly_t, 2));
                    if (sf_t mod 2 == 0) vfx_burst_fire(fx2, fy2, 2, 0.7);
                }
                // 聚点也开始喷火焰引导它们
                vfx_burst_fire(gather_x + random_range(-10, 10), gather_y + random_range(-10, 10), 2, 1.2);
            }

            // Phase 5: 聚点剧烈燃烧膨胀 (42-54帧)
            if (sf_t >= merge_fire_timing.gather_burst_start && sf_t < merge_fire_timing.launch_frame)
            {
                vfx_burst_fire(gather_x + random_range(-25, 25), gather_y + random_range(-15, 15),
                    4 + inf.total / 2, 1.8);
                vfx_burst_glow(gather_x, gather_y, 3 + inf.total / 3, c_orange);
            }
        }

        // ===== 超级火球发射后：原有的飞行 + 命中逻辑 =====
        if (sf_t >= merge_fire_timing.launch_frame && fx_t < merge_fire_timing.hit_ratio)
        {
            var sf_x = lerp(active_vfx.sx, active_vfx.tx, (sf_t - merge_fire_timing.launch_frame) / max(1, (sf_duration * merge_fire_timing.hit_ratio - merge_fire_timing.launch_frame)));
            var sf_y = lerp(active_vfx.sy, active_vfx.ty, (sf_t - merge_fire_timing.launch_frame) / max(1, (sf_duration * merge_fire_timing.hit_ratio - merge_fire_timing.launch_frame)));
            vfx_burst_fire(sf_x, sf_y, 8, 2);
        }
        // 命中爆炸（要确保不早于 54 帧之后才会触发）
        var sf_hit_frame = max(floor(sf_duration * merge_fire_timing.hit_ratio), merge_fire_timing.hit_min_frame);
        if (sf_t == sf_hit_frame)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 70, "fire");
            vfx_burst_glow(active_vfx.tx, active_vfx.ty, 30, c_yellow);
        }
        if (sf_t == sf_hit_frame + 4)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 30, "fire");
            vfx_burst_glow(active_vfx.tx, active_vfx.ty, 12, c_orange);
        }
        if (sf_t == sf_hit_frame + 8)
        {
            vfx_burst_explosion(active_vfx.tx, active_vfx.ty, 18, "fire");
        }
    }

    if (active_vfx.timer >= active_vfx.duration)
    {
        if (active_vfx.kind == "frost_chain" && instance_exists(active_vfx.target))
            active_vfx.target.image_angle = active_vfx.target_angle;

        var solar_vfx_finished = (active_vfx.kind == "forbidden_solar_breath");
        array_delete(card_vfx, vfx_update_index, 1);

        if (solar_vfx_finished && instance_exists(pending_solar_card))
        {
            var solar_card_to_resolve = pending_solar_card;
            var solar_target_to_hit = pending_solar_target;
            pending_solar_card = noone;
            pending_solar_target = noone;

            if (instance_exists(solar_target_to_hit))
                card_play_effects(solar_card_to_resolve, char_1, solar_target_to_hit);

            if (instance_exists(solar_card_to_resolve))
                with (solar_card_to_resolve) instance_destroy();
        }
    }
    else
        card_vfx[vfx_update_index] = active_vfx;
}

// 倒计时逐项释放：前一项的演出结束后才结算下一项，避免多个倒计时同帧爆发。
if (countdown_fire_delay > 0) countdown_fire_delay--;
if (turn_state!="turn_intro" && array_length(countdown_fire_queue) > 0
&& countdown_fire_delay <= 0
&& array_length(card_vfx) == 0
&& !selection_active && !discover_active && !scry_active && !pile_view_active)
{
    var queued_countdown = countdown_fire_queue[0];
    array_delete(countdown_fire_queue, 0, 1);
    countdown_fire(queued_countdown);
    countdown_fire_delay = 8;
}

// 查看牌堆时暂停其他战斗操作。
if (pile_view_active)
{
    if (mouse_wheel_up()) pile_view_scroll = max(0, pile_view_scroll - 1);
    if (mouse_wheel_down())
    {
        var card_h = 220;
        if (array_length(pile_view_cards) > 0 && instance_exists(pile_view_cards[0]))
            card_h = sprite_get_height(pile_view_cards[0].sprite_index) * pile_view_card_scale;
        var start_y = 280;
        var bottom_limit = room_height * 0.84;
        var visible_rows = max(1, floor((bottom_limit - start_y - card_h * 0.5) / pile_view_row_height) + 1);
        var total_rows = ceil(array_length(pile_view_cards) / pile_view_columns);
        pile_view_scroll = min(max(0, total_rows - visible_rows), pile_view_scroll + 1);
    }

    if (mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
    {
        if (mx >= room_width * 0.42 && mx <= room_width * 0.58
        && my >= room_height * 0.88 && my <= room_height * 0.96)
            pile_view_close();
        else if (mx < 18 || mx > room_width - 18 || my < 18 || my > room_height - 18)
            pile_view_close();
    }
    exit;
}

if (discard_choice_active)
{
    discard_choice_hover_card = noone;
    for (var di = array_length(discard_choice_options) - 1; di >= 0; di--)
    {
        var hover_opt = discard_choice_options[di];
        if (!instance_exists(hover_opt.card)) continue;
        var old_y = hover_opt.card.y;
        hover_opt.card.y -= 24;
        var hover_hit = card_point_inside_rotated(hover_opt.card, mx, my, 1.08);
        hover_opt.card.y = old_y;
        if (hover_hit)
        {
            discard_choice_hover_card = hover_opt.card;
            break;
        }
    }

    if (mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
    {
        if (mx >= discard_choice_x1 && mx <= discard_choice_x2
        && my >= discard_choice_y1 && my <= discard_choice_y2)
        {
            discard_choice_finish();
            exit;
        }

        for (var di = 0; di < array_length(discard_choice_options); di++)
        {
            var opt = discard_choice_options[di];
            if (!instance_exists(opt.card)) continue;
            var old_y = opt.card.y;
            if (opt.card == discard_choice_hover_card) opt.card.y -= 24;
            var card_hit = card_point_inside_rotated(opt.card, mx, my, 1.08);
            opt.card.y = old_y;
            if (card_hit)
            {
                if (opt.selected)
                    opt.selected = false;
                else
                {
                    var selected_count = 0;
                    for (var si = 0; si < array_length(discard_choice_options); si++)
                        if (discard_choice_options[si].selected) selected_count++;
                    if (selected_count < discard_choice_max) opt.selected = true;
                }
                break;
            }
        }
    }

    exit;
}

// 占卜界面：暂停其他操作，只处理悬停、拖动、排序和确认。
if (scry_active)
{
    scry_hover_card = noone;

    // 从最上层开始检测鼠标悬停的卡牌。
    if (!instance_exists(scry_drag_card))
    {
        for (var si = 1; si >= 0 && scry_hover_card == noone; si--)
        {
            var list = (si == 0) ? scry_top : scry_bottom;
            for (var ci = array_length(list) - 1; ci >= 0; ci--)
            {
                var card = list[ci];
                if (!instance_exists(card)) continue;

                var hw = sprite_get_width(card.sprite_index) * scry_scale * 0.5;
                var hh = sprite_get_height(card.sprite_index) * scry_scale * 0.5;
                if (point_in_rectangle(mx, my, card.x - hw, card.y - hh,
                    card.x + hw, card.y + hh))
                {
                    scry_hover_card = card;
                    break;
                }
            }
        }
    }

    if (mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
    {
        if (mx >= scry_confirm_x1 && mx <= scry_confirm_x2
        && my >= scry_confirm_y1 && my <= scry_confirm_y2)
        {
            scry_finish();
            exit;
        }

        scry_drag_card = noone;
        for (var si = 0; si < 2 && scry_drag_card == noone; si++)
        {
            var list = (si == 0) ? scry_top : scry_bottom;
            for (var ci = array_length(list) - 1; ci >= 0; ci--)
            {
                var card = list[ci];
                if (!instance_exists(card)) continue;
                var hw = sprite_get_width(card.sprite_index) * scry_scale * 0.5;
                var hh = sprite_get_height(card.sprite_index) * scry_scale * 0.5;
                if (point_in_rectangle(mx, my, card.x - hw, card.y - hh, card.x + hw, card.y + hh))
                {
                    scry_drag_card = card;
                    scry_hover_card = noone;
                    break;
                }
            }
        }
    }

    if (instance_exists(scry_drag_card) && mouse_check_button(mb_left))
    {
        scry_drag_card.x = mx;
        scry_drag_card.y = my;
    }

    if (mouse_check_button_released(mb_left) && instance_exists(scry_drag_card))
    {
        var moving = scry_drag_card;
        var was_top = false;
        for (var oi = 0; oi < array_length(scry_top); oi++)
        {
            if (scry_top[oi] == moving)
            {
                array_delete(scry_top, oi, 1);
                was_top = true;
                break;
            }
        }
        if (!was_top)
        {
            for (var oi = 0; oi < array_length(scry_bottom); oi++)
            {
                if (scry_bottom[oi] == moving)
                {
                    array_delete(scry_bottom, oi, 1);
                    break;
                }
            }
        }

        if (my < room_height * 0.52)
        {
            var insert_at = 0;
            while (insert_at < array_length(scry_top) && scry_top[insert_at].x < mx) insert_at++;
            array_insert(scry_top, insert_at, moving);
        }
        else
        {
            var insert_at = 0;
            while (insert_at < array_length(scry_bottom) && scry_bottom[insert_at].x < mx) insert_at++;
            array_insert(scry_bottom, insert_at, moving);
        }
        scry_drag_card = noone;
        scry_layout();
    }

    exit;
}


// ---------------------------------
// 战斗奖励：只处理三选一和跳过
// ---------------------------------
if (turn_state == "reward")
{
    if (mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
    {
        for (var wi = 0; wi < array_length(reward_options); wi++)
        {
            var wopt = reward_options[wi];

            if (instance_exists(wopt) && position_meeting(mx, my, wopt))
            {
                finish_reward(wopt);
                exit;
            }
        }

        if (mx >= skip_x1 && mx <= skip_x2 && my >= skip_y1 && my <= skip_y2)
        {
            finish_reward(noone);
        }
    }

    exit;
}
// ---------------------------------
// 发现界面：暂停游戏，只处理三选一的点击
// （此时无法收起手牌、结束回合、抽牌，敌人回合和延迟效果也暂停）
// ---------------------------------
if (discover_active)
{
    if (mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
    {
        for (var di = 0; di < array_length(discover_options); di++)
        {
            var dopt = discover_options[di];

            if (instance_exists(dopt) && position_meeting(mx, my, dopt))
            {
                pick_discover(dopt);
                break;
            }
        }
    }

    exit;
}

// ---------------------------------
// 手牌选择界面：只允许选择符合条件的手牌，右侧按钮确认
// ---------------------------------
var selection_was_active = selection_active;
selection_hover_card = noone;
if (selection_active)
{
    // 选择界面也沿用普通手牌的悬停检测，确保所有选牌效果都能预览。
    for (var hi = array_length(hand) - 1; hi >= 0; hi--)
    {
        var hcard = hand[hi];
        if (!instance_exists(hcard) || !selection_can_select(hcard)) continue;
        var old_y = hcard.y;
        hcard.y -= 22;
        var card_hit = card_point_inside_rotated(hcard, mx, my, 1.12);
        hcard.y = old_y;
        if (card_hit)
        {
            selection_hover_card = hcard;
            break;
        }
    }
}
if (selection_active && mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
{
    if (mx >= end_button_x1 && mx <= end_button_x2
    &&  my >= end_button_y1 && my <= end_button_y2)
    {
        selection_finish();
    }
    else
    {
        for (var si = array_length(hand) - 1; si >= 0; si--)
        {
            var scard = hand[si];
            if (!instance_exists(scard)) continue;
            var old_y = scard.y;
            if (scard == selection_hover_card) scard.y -= 22;
            var card_hit = card_point_inside_rotated(scard, mx, my, 1.12);
            scard.y = old_y;
            if (card_hit)
            {
                if (selection_can_select(scard))
                {
                    selection_toggle(scard);
                }
                else
                {
                    warning_text = "这张牌不能选择";
                    warning_timer = 45;
                }
                break;
            }
        }
    }
}
if (warning_timer > 0) warning_timer--;
// 选择手牌期间暂停延迟效果，避免遮罩界面还未确认就发生战斗结算
if (!selection_active && !selection_was_active)
{
    // 延迟触发的卡牌效果（比如 2 号牌两次伤害之间的间隔）
    for (var di = array_length(pending_effects) - 1; di >= 0; di--)
    {
        var pend = pending_effects[di];
        pend.timer--;

        if (pend.timer <= 0)
        {
            card_apply_effect(pend.effect, pend.value, pend.target, pend.enemy);
            array_delete(pending_effects, di, 1);
        }
    }
}

// 所有敌人阵亡后，等待延迟效果和视觉特效都结束，再进入奖励。
if (battle_victory_pending && array_length(pending_effects) == 0
&& array_length(card_vfx) == 0 && !selection_active && !discover_active && !scry_active
&& !discard_choice_active)
{
    battle_won();
}

// ---------------------------------
// 0. 敌人回合：出手 → 轮换 → 出手 → 轮换 → 出手
// ---------------------------------
if (turn_state == "enemy")
{
    enemy_timer++;

    // 出手前等 enemy_delay 帧；出手后等 enemy_rotate_delay 帧再轮换
    var enemy_wait = (enemy_phase == "attack") ? enemy_delay : enemy_rotate_delay;

    if (enemy_timer >= enemy_wait)
    {
        enemy_timer = 0;

        if (enemy_phase == "attack")
        {
            // 前场被锁定或中途减员时，已行动者不能重复出手。
            for (var ai=0;ai<array_length(enemies);ai++)
            {
                var attacker=enemies[ai];
                if (!instance_exists(attacker) || attacker.has_acted) continue;
                monster_take_turn(attacker);
                break;
            }
            enemy_phase="rotate";
        }
        else if (enemies_any_pending())
        {
            rotate_enemy_clockwise();
            enemy_phase="attack";
        }
        // 最后一击后继续更新特效，不再执行敌方攻击或轮换。
        if (turn_state=="enemy" && !battle_victory_pending && !enemies_any_pending())
        {
            turn_state="turn_intro";
            turn_intro_frame=0;
        }
    }
}
else if (turn_state=="turn_intro" && !battle_victory_pending
    && !vfx_paused_now && !selection_active && !dbg_picker_active)
{
    if (turn_intro_frame < turn_rest_frames)
        turn_intro_frame++;
    else
    {
        var ember_pending=false;
        for (var trail_i=0;trail_i<array_length(su_guard_trails);trail_i++)
            if (su_guard_trails[trail_i].kind=="ember") ember_pending=true;
        if (!ember_pending && array_length(pending_effects)==0) turn_intro_frame++;
    }
}

if (turn_state=="turn_intro" && !battle_victory_pending
    && turn_intro_frame>=turn_rest_frames+turn_banner_frames)
{
    turn_state="player";
// 战斗回合数 +1，按遭遇表让增援入场
battle_round++;

for (var ri = 0; ri < array_length(global.encounter.reinf); ri++)
{
    var rf = global.encounter.reinf[ri];

    if (rf.round == battle_round && array_length(enemies) < 3)
    {
        enemies[array_length(enemies)] = spawn_enemy(rf.id, array_length(enemies));
    }
}

// 禁咒风暴：每个新玩家回合开始时提升一级并再次轰击所有敌人。
if (forbidden_storm_active)
{
    var forbidden_storm_prev_level = forbidden_storm_level;
    forbidden_storm_level = min(3, forbidden_storm_level + 1);

    // 每个回合开始都在敌方场地中央掀起一次风柱演出
    forbidden_storm_pulse = 72;
    vfx_do_screen_shake(4 + forbidden_storm_level * 4, 15 + forbidden_storm_level * 4);
    vfx_burst_wind(room_width * 0.70, room_height * 0.66,
        10 * forbidden_storm_level, 0, 6);
    if (forbidden_storm_level > forbidden_storm_prev_level)
    {
        vfx_burst_glow(room_width * 0.70, room_height * 0.60,
            16 * forbidden_storm_level, make_color_rgb(180, 225, 235));
    }

    forbidden_storm_damage += 10;
    var forbidden_storm_round_targets = copy_array(enemies);
    for (var fsr = 0; fsr < array_length(forbidden_storm_round_targets); fsr++)
    {
        var fsr_enemy = forbidden_storm_round_targets[fsr];
        if (instance_exists(fsr_enemy))
            deal_damage(fsr_enemy, forbidden_storm_damage, DamageType.MAGIC);
    }
}

// 禁咒寒灾：持续99个玩家回合；新出现的敌人也会获得剩余回合数的状态标记。
if (forbidden_frost_turns > 0)
{
    forbidden_frost_turns = max(0, forbidden_frost_turns - 1);
    for (var ffr = 0; ffr < array_length(enemies); ffr++)
    {
        var ffr_enemy = enemies[ffr];
        if (!instance_exists(ffr_enemy)) continue;
        status_init(ffr_enemy);
        ffr_enemy.status_stacks[StatusType.FORBIDDEN_FROST] = forbidden_frost_turns;
    }
}

// 敌人"令你下回合第一张牌费用+1"在这个回合生效
first_cost_up = pending_cost_up;
pending_cost_up = 0;

// 基础费用 + 上回合效果带来的额外费用，用完后清零
energy = max_energy + next_turn_energy_bonus;
next_turn_energy_bonus = 0;

// 本回合打出的牌记录清零
turn_played_ids = [];
combo_previous_card_id = -1;
starter_actions_this_turn = 0;
wind_blade_bonus = 0;
witch_chant_used = false;
starter_played_this_turn = array_create(5, false);
starfire_ready = (get_status(char_1, StatusType.STARFIRE) > 0);

// 新回合：护甲清零（疾风步的"护甲保留"这一次不清零）；临时魔力、熔岩加护结束
with (obj_character_1)
{
    if (get_status(id, StatusType.ARMOR_KEEP) > 0)
    {
        clear_status(id, StatusType.ARMOR_KEEP);
    }
    else
    {
        armor_general = 0;
        armor_physical = 0;
        armor_magic = 0;
    }

    clear_status(id, StatusType.TEMP_MAGIC);
    if (get_status(id,StatusType.LAVA_WARD)>0)
    {
        array_push(obj_hand_controller.su_guard_trails,{kind:"cool",age:0,life:29,sx:x,sy:y,
            rw:clamp(sprite_width*0.39,48,117),rh:clamp(sprite_height*0.5,80,205)});
        obj_hand_controller.su_ward_age=-1;
        obj_hand_controller.su_ward_hit=0;
    }
    clear_status(id, StatusType.LAVA_WARD);
    clear_status(id, StatusType.ROCK_WALL);
}

// 地岳·镇垒给予目标角色的护甲翻倍只持续到这次玩家回合开始
if (instance_exists(char_2)) clear_status(char_2, StatusType.ROCK_WALL);
if (instance_exists(char_3)) clear_status(char_3, StatusType.ROCK_WALL);
if (instance_exists(char_4)) clear_status(char_4, StatusType.ROCK_WALL);
rock_wall_ready = false;

// 新回合：星光可以再次使用；星印持续两个敌方回合。
turn_serial++;
next_card_discount = 0;
if (instance_exists(char_2))
{
    char_2.starlight_used = false;
    if (char_2.enemy_debuff_turns > 0) char_2.enemy_debuff_turns--;

    // 炫技：若上一个敌方回合没有受到伤害，本场战斗中本牌获得的护甲提高3点。
    if (char_2.showmanship_active)
    {
        if (!char_2.showmanship_hit) char_2.showmanship_bonus += 3;
        char_2.showmanship_active = false;
        char_2.showmanship_hit = false;
    }

    // 参商：标记只持续两回合
    if (char_2.retreat_mark_turns > 0)
    {
        char_2.retreat_mark_turns--;
        if (char_2.retreat_mark_turns <= 0) char_2.retreat_mark_target = noone;
    }
}

// 临时属性与天河渡的分担效果只持续到本回合开始。
for (var fi = 0; fi < array_length(party_insts); fi++)
{
    var friend = party_insts[fi];
    if (!instance_exists(friend)) continue;
    clear_status(friend, StatusType.TEMP_MAGIC);
    clear_status(friend, StatusType.TEMP_STRENGTH);
    friend.shared_damage_owner = noone;
}
team_echo_used = array_create(5, false);

// 心羽：新回合更新战斗内的一回合标记。
if (instance_exists(char_3))
{
    char_3.hp_lost_last_turn = char_3.hp_lost_this_turn;
    char_3.hp_lost_this_turn = false;
    char_3.unload_used = false;
    char_3.sword_shadow_used = false;
    char_3.history_used = false;
    char_3.no_attack_this_turn = false;

    // 蓄势的剑招加成持续到当前回合结束。
    if (char_3.temp_sword_form_active)
    {
        char_3.temp_sword_form = 0;
        char_3.temp_sword_form_active = false;
    }
    if (char_3.pending_sword_form > 0)
    {
        char_3.temp_sword_form = char_3.pending_sword_form;
        char_3.pending_sword_form = 0;
        char_3.temp_sword_form_active = true;
    }

    // 纳剑：上回合先锋成立时，本回合获得3点力量。
    if (char_3.next_strength_bonus > 0)
    {
        add_status(char_3, StatusType.STRENGTH, char_3.next_strength_bonus);
        char_3.next_strength_bonus = 0;
    }

    // 古战场：每回合获得1点力量，并将一张虚无猩红洗入抽牌堆。
    if (char_3.ancient_battlefield_active)
    {
        add_status(char_3, StatusType.STRENGTH, 1);
        character3_add_scarlet_to_deck(1, true);
    }

    // 赤潮：每回合开始将一张猩红洗入抽牌堆。
    if (char_3.red_tide_active)
        character3_add_scarlet_to_deck(1, false);

    // 煞：每回合开始将三张猩红洗入抽牌堆。
    if (char_3.scarlet_retain_active)
        character3_add_scarlet_to_deck(3, false);

    // 无尽血战：每回合开始获得3层血色。
    if (char_3.endless_blood_war_active)
        add_status(char_3, StatusType.BLOOD, 3);
}

// 脆弱持续回合数：每个新的玩家回合开始时，所有敌人的脆弱减少1。
for (var vi = 0; vi < array_length(enemies); vi++)
{
    var vulnerable_enemy = enemies[vi];
    if (instance_exists(vulnerable_enemy)
    && get_status(vulnerable_enemy, StatusType.VULNERABLE) > 0)
        remove_status_stack(vulnerable_enemy, StatusType.VULNERABLE, 1);
}

// 同尘授予的星光支付只持续当前回合。
for (var hi = 0; hi < array_length(hand); hi++)
    if (instance_exists(hand[hi])) hand[hi].starlight_enabled = false;

// 前场锁定只持续到下个玩家回合开始。
for (var ei = 0; ei < array_length(enemies); ei++)
    if (instance_exists(enemies[ei])) enemies[ei].force_front = false;

// 倒计时：所有倒计时 -1，到 0 的立刻触发
countdown_tick();

if (char_is_alive(char_1))
{
    // 阅读不是战斗永久状态，会被下一张普通状态牌替换；每回合只触发一次。
    if (get_status(char_1, StatusType.READING) > 0 && !reading_flip_pending && !reading_flip_active)
    {
        reading_flip_pool = discover_pool_char(1);
        reading_flip_count = 3;
        reading_flip_tag = "reading";
        reading_flip_pending = true;
    }

    // 风息庭：每回合开始，将一张风刃置入手牌
    repeat (get_status(char_1, StatusType.WIND_COURT))
    {
        // 风庭先向内收束，再将新生成的风刃送入手牌。
        state_card_vfx_trigger(char_1, 44, 1.35);
        add_card_to_hand_id(2, -1, 0);
        card_vfx_add("wind_draw", noone, char_1);
    }
}

// 精进：每回合开始，每层往手牌里放一张 0 费的练心
if (char_is_alive(char_3))
{
    repeat (get_status(char_3, StatusType.DILIGENCE))
    {
        add_card_to_hand_id(208, 0, 0);
    }
}

// 紫微垣：每回合开始先占卜2；占卜确认后再进行常规抽牌。
if (char_is_alive(char_2) && char_2.purple_star)
{
    draw_after_scry = 5;
    scry_start(2 + char_2.scry_bonus);
    if (!scry_active && draw_after_scry > 0)
    {
        var pending_draw = draw_after_scry;
        draw_after_scry = 0;
        draw_cards(pending_draw);
    }
}
else
{
    draw_after_scry = 0;
    draw_cards(5);
}
}

// 吟唱禁咒的展开动画结束后，才打开四选一，避免选择界面遮住施法过程。
if (forbidden_discover_pending)
{
    forbidden_discover_timer = max(0, forbidden_discover_timer - 1);
    if (forbidden_discover_timer <= 0)
    {
        forbidden_discover_pending = false;
        request_discover([
            card_get_object(61), card_get_object(62),
            card_get_object(63), card_get_object(64)
        ], 4, "forbidden_spell");
    }
}

// ---------------------------------
// 0.5 悬停检测：找出鼠标下最上层的手牌
// ---------------------------------
hover_card = noone;

if (turn_state == "player" && !selection_active && !hand_collapsed && drag_card == noone)
{
    // 从后往前找，优先选中最上层的牌
    for (var i = array_length(hand) - 1; i >= 0; i--)
    {
        var c = hand[i];

        if (!instance_exists(c)) continue;
        if (variable_instance_exists(c, "merge_anim_active") && c.merge_anim_active) continue;
        if (!variable_instance_exists(c, "rest_x")) continue;

        // 用"静止位置"判断：牌上浮后鼠标不会掉出牌外，避免上下抖动
        var ox = c.rest_x - c.x;
        var oy = c.rest_y - c.y;

        if (position_meeting(mx - ox, my - oy, c))
        {
            hover_card = c;
            break;
        }
    }
}
// 牌堆图标可在玩家回合外查看；打开后本帧不再处理其他点击。
if (!pile_view_active && !selection_active && !discover_active
&& !scry_active && !discard_choice_active
&& mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
{
    if (mx >= deck_pile_x - 48 && mx <= deck_pile_x + 48
    && my >= deck_pile_y - 62 && my <= deck_pile_y + 62)
    {
        pile_view_open("deck");
        exit;
    }
    if (mx >= discard_pile_x - 48 && mx <= discard_pile_x + 48
    && my >= discard_pile_y - 62 && my <= discard_pile_y + 62)
    {
        pile_view_open("discard");
        exit;
    }
}

// ---------------------------------
// 1. 鼠标按下：抽牌、收起手牌或开始拖牌
// ---------------------------------


    if (turn_state == "player" && !selection_was_active && !selection_active && mouse_check_button_pressed(mb_left) && !dbg_ui_hover)
{
    // 点击两叠牌，查看其中的内容。
if (mx >= deck_pile_x - 48 && mx <= deck_pile_x + 48
&& my >= deck_pile_y - 62 && my <= deck_pile_y + 62)
{
    pile_view_open("deck");
}
else if (mx >= discard_pile_x - 48 && mx <= discard_pile_x + 48
&& my >= discard_pile_y - 62 && my <= discard_pile_y + 62)
{
    pile_view_open("discard");
}
else
	// 测试按钮：发现一张场上角色的牌（临时）
if (mx >= test_x1 && mx <= test_x2
&&  my >= test_y1 && my <= test_y2)
{
    start_discover(discover_pool_field(), 7);
}
// 回合结束按钮

    // 回合结束按钮
    else if (mx >= end_button_x1 && mx <= end_button_x2
    &&  my >= end_button_y1 && my <= end_button_y2)
    {
        // 明澈：回合结束前可选一张手牌洗入抽牌堆，也可以不选。
        if (char_is_alive(char_2) && char_2.mingche_active && array_length(hand) > 0)
            selection_start(0, "multi", 0, 1, { kind: "mingche_end_turn" });
        else
            end_player_turn();
    }
    // 抽牌按钮
   // 抽牌按钮
else if (mx >= button_x1 && mx <= button_x2
&&  my >= button_y1 && my <= button_y2)
{
    // 手牌已满：不抽牌，也不消耗牌堆
    if (array_length(hand) >= max_hand_size)
    {
        warning_text = "手牌已满";
        warning_timer = 90;
    }
    // 抽牌按钮
else if (mx >= button_x1 && mx <= button_x2
&&  my >= button_y1 && my <= button_y2)
{
    // 手牌已满：不抽牌，也不消耗牌堆
    if (array_length(hand) >= max_hand_size)
    {
        warning_text = "手牌已满";
        warning_timer = 90;
    }
    else
    {
        draw_cards(1);
    }
}
}
    // 右下角按钮：收起手牌（手牌已收起时，点右下角任意位置都能展开）
    else if (!hand_collapsed
    && mx >= hand_toggle_x1 && mx <= hand_toggle_x2
    && my >= hand_toggle_y1 && my <= hand_toggle_y2)
    {
        hand_collapsed = true;
    }
    // 收起或展开手牌
    else if (hand_collapsed)
    {
        if (mx >= room_width - 180
        &&  my >= room_height - 180)
        {
            hand_collapsed = false;
        }
    }
    else if (my < room_height * 0.42)
    {
        hand_collapsed = true;
    }
    // 手牌展开时，尝试抓起一张牌
    // 手牌展开时，抓起悬停的那张牌
else if (!hand_collapsed && hover_card != noone)
{
    drag_card = hover_card;

    drag_offset_x = drag_card.x - mx;
    drag_offset_y = drag_card.y - my;

    // 让被抓起的牌显示在最前面
    drag_card.depth = -10000;
// 指向型卡牌：拿起后卡牌凭空消失，改为显示箭头
if (card_needs_target(drag_card.card_id))
{
    drag_card.visible = false;
}
    // 开始拖动后不再显示预览
    hover_card = noone;
    }
}

// ---------------------------------
// 2. 拖动中的卡牌跟随鼠标
// ---------------------------------

if (drag_card != noone)
{
    if (instance_exists(drag_card))
    {
        if (mouse_check_button(mb_left))
{
	// 拖动的牌属于已阵亡的角色：持续提示
if (card_owner_dead(drag_card.card_id))
{
    warning_text = "该角色已阵亡";
    warning_timer = 30;
}
    // 指向型卡牌不跟随鼠标，留在原地（已隐藏），由箭头代替
    if (!card_needs_target(drag_card.card_id))
    {
        drag_card.x = mx + drag_offset_x;
        drag_card.y = my + drag_offset_y;

        // 拖动时回到原始大小
        drag_card.image_xscale = lerp(drag_card.image_xscale, drag_card.hand_base_xscale, 0.3);
        drag_card.image_yscale = lerp(drag_card.image_yscale, drag_card.hand_base_yscale, 0.3);
    }
}
	}


        // ---------------------------------
        // 3. 松开鼠标：判断是否打出卡牌
        // ---------------------------------

        if (mouse_check_button_released(mb_left))
{
    var released_card = drag_card;

var target = noone;          // 指向我方角色的牌：选中的我方角色
var target_enemy = noone;    // 指向敌方的牌：选中的敌人
var can_play = false;

var tkind = card_target_kind(released_card.card_id);

if (tkind == TargetKind.FRIEND)
{
    // 必须松手在我方角色身上才算打出
    target = instance_position(mx, my, obj_character_1);
    if (card_requires_other_friend(released_card.card_id) && target == char_2)
        target = noone;
    can_play = (target != noone);

    // 先把卡牌显示回来：打出会被销毁，没打出就飞回手牌
    released_card.visible = true;
}
else if (tkind == TargetKind.ENEMY)
{
    // 必须松手在敌人身上才算打出（前场、后场的敌人都可以）
    target_enemy = instance_position(mx, my, obj_enemy_1);
    can_play = (target_enemy != noone);

    released_card.visible = true;
}

else
{
    // 普通牌：卡牌中心高于屏幕中央才算打出
    can_play = (released_card.y < room_height * 0.5);
}
// 无法被打出的牌（猩红）：拖出去也回到手牌
if (can_play && card_is_unplayable(released_card.card_id))
{
    can_play = false;
    warning_text = "无法打出";
    warning_timer = 90;
}

// 这张牌的拥有者已阵亡：无法使用（通用牌没有拥有者，不受影响）
if (can_play && card_owner_dead(released_card.card_id))
{
    can_play = false;
    warning_text = "该角色已阵亡";
    warning_timer = 90;
}

// 指向我方的牌不能指向已阵亡的角色
if (can_play && target != noone && target.is_dead)
{
    can_play = false;
    warning_text = "该角色已阵亡";
    warning_timer = 90;
}
// 需要其他友方角色的牌不能选择尘自己。
if (can_play && (released_card.card_id == 110 || released_card.card_id == 135 || released_card.card_id == 139)
&& target == char_2)
{
    can_play = false;
    warning_text = "请选择其他友方角色";
    warning_timer = 90;
}

// 需要手牌里有指定的牌才能打出（比如风助火势需要风刃）
var need_id = card_requirement(released_card.card_id);

if (can_play && need_id > 0 && !hand_has_card(need_id, released_card))
{
    can_play = false;
    warning_text = "手牌中没有所需的牌";
    warning_timer = 90;
}

if (can_play && released_card.card_id == 35 && array_length(hand) <= 1)
{
    can_play = false;
    warning_text = "手牌中没有可转化的牌";
    warning_timer = 90;
}

// 纳剑：先锋成立后，本回合心羽不能使用攻击牌。
if (can_play && card_get_owner(released_card.card_id) == 3
&& char_3.no_attack_this_turn && card_get_type(released_card.card_id) == CardType.ATTACK)
{
    can_play = false;
    warning_text = "本回合无法使用攻击牌";
    warning_timer = 90;
}

if (can_play && released_card.card_id == 46)
{
    var has_sulingxi_starter = false;
    for (var si = 0; si < array_length(hand); si++)
    {
        var starter_card = hand[si];
        if (starter_card != released_card && instance_exists(starter_card)
        && starter_card.card_id >= 1 && starter_card.card_id <= 4)
        {
            has_sulingxi_starter = true;
            break;
        }
    }
    if (!has_sulingxi_starter)
    {
        can_play = false;
        warning_text = "手牌中没有苏灵兮的初始牌";
        warning_timer = 90;
    }
}
if (can_play)
{
        var released_id = released_card.card_id;
        var cost = max(card_current_cost(released_card) + first_cost_up - next_card_discount, 0);
        var printed_star_cost = card_star_cost(released_id);
        var shortage = max(cost - energy, 0);
        var can_convert_star = card_uses_starlight(released_id)
            || (variable_instance_exists(released_card, "starlight_enabled") && released_card.starlight_enabled);
        var star_conversion = 0;
        var total_star_pay = printed_star_cost;
        var can_play = (energy >= cost);

        if (instance_exists(char_2))
        {
            if (shortage > 0 && can_convert_star
            && (!char_2.starlight_used || char_2.starlight_unlimited))
            {
                star_conversion = shortage;
                can_play = true;
            }

            total_star_pay += star_conversion;
            if (char_2.starlight < total_star_pay) can_play = false;
        }
        else if (total_star_pay > 0)
        {
            can_play = false;
        }

        // 助星捷辰一场战斗只能使用一次。
        if (released_id == 140 && char_2.assist_star_used) can_play = false;

// 费用和星光都不足：不打出，牌自动飞回手牌
if (!can_play)
{
    warning_text = (printed_star_cost > 0 || star_conversion > 0) ? "星光或费用不足" : "费用不足";
    warning_timer = 90;
}
else
{
    energy -= min(energy, cost);
    next_card_discount = 0;
    if (total_star_pay > 0) char_2.starlight -= total_star_pay;
    if (star_conversion > 0 && !char_2.starlight_unlimited) char_2.starlight_used = true;
	first_cost_up = 0;   // 本回合使用的第一张牌已经用掉了这个费用加成
    combo_previous_card_id = (array_length(turn_played_ids) > 0)
        ? turn_played_ids[array_length(turn_played_ids) - 1] : -1;
	turn_played_ids[array_length(turn_played_ids)] = released_id;   // 记录本回合打出的牌

// 阅读：打出本回合发现的牌时获得1费（一次性）
if (variable_instance_exists(released_card, "reading_bonus") && released_card.reading_bonus)
{
    energy += 1;
    released_card.reading_bonus = false;
}

// 星火与燎原若在本回合已经使用过初始牌后才打出，则留到下回合触发
if (released_id == 23)
{
    var starter_before_starfire = false;
    for (var si = 0; si < array_length(turn_played_ids) - 1; si++)
    {
        if (card_is_starter(turn_played_ids[si]) && card_get_owner(turn_played_ids[si]) == 1) starter_before_starfire = true;
    }
    starfire_ready = !starter_before_starfire;
}

    var ctype = card_get_type(released_id);

    // 地岳·镇垒强化后的岩盾：被指定的角色进入前场，并在本回合获得的护甲翻倍
    if (released_id == 4 && rock_wall_ready && target != noone)
    {
        bring_to_front(target);
        add_status(target, StatusType.ROCK_WALL, 1);
    }

    // 记录各角色本回合是否打出过攻击牌。
    var attack_owner_n = card_get_owner(released_id);
    if (ctype == CardType.ATTACK && attack_owner_n == 2)
        char_2.attack_cards_used_battle++;

    // 剑鸣：每使用一张剑招，消耗一层免费次数。
    if (ctype == CardType.ATTACK && attack_owner_n == 3
    && card_has_tag(released_id, CardTag.SWORD)
    && char_3.sword_song_charges > 0)
        char_3.sword_song_charges--;
    if (ctype == CardType.ATTACK)
    {
        if (attack_owner_n > 0)
        {
            attack_used_this_turn[attack_owner_n] = true;
        }
        else if (target != noone)
        {
            // 通用攻击牌把攻击记录到被指定的友方角色名下
            if (target == char_1) attack_used_this_turn[1] = true;
            else if (target == char_2) attack_used_this_turn[2] = true;
            else if (target == char_3) attack_used_this_turn[3] = true;
            else if (target == char_4) attack_used_this_turn[4] = true;
        }
    }

// 攻击牌：对应角色先进入前场
// 攻击牌：所属角色先进入前场（通用攻击牌没有所属角色，不用换人）
if (ctype == CardType.ATTACK && !card_has_tag(released_id, CardTag.RANGED))
{
    var who = card_get_character(released_id);

    if (who > 0)
    {
        bring_to_front(variable_instance_get(id, "char_" + string(who)));
    }
    else if (target != noone)
    {
        // 通用攻击牌（打击）：被指定的友方角色上场出手
        // （不想让它上场，删掉下面这一行）
        bring_to_front(target);
    }
}
// 先把这张牌从手牌数组移除
// （这样"抽牌"效果检查手牌上限时，不会把这张已经打出的牌算进去）
for (var j = 0; j < array_length(hand); j++)
{
    if (hand[j] == released_card)
    {
        array_delete(hand, j, 1);
        break;
    }
}

// 状态牌打出后不进弃牌堆，其余牌进入弃牌堆
// 消耗牌（状态牌、剑招牌）打出后不进弃牌堆
if (!card_is_exhaust(released_id))
{
    discard_pile[array_length(discard_pile)] = card_entry_from_instance(released_card);
}
// 状态牌：一个角色同一时间只能有一个状态牌的效果，先顶掉旧的，再让新的生效
if (ctype == CardType.STATUS)
{
    var owner_n = card_get_owner(released_id);

    if (owner_n > 0)
    {
        state_card_played(variable_instance_get(id, "char_" + string(owner_n)), released_id);
        state_card_vfx_set(variable_instance_get(id, "char_" + string(owner_n)), released_id);
    }
}
// 触发这张牌的所有效果（数值全部来自 scr_card_data）
var effect_target = (target != noone) ? target : front_char;
var front_enemy = (array_length(enemies) > 0) ? enemies[0] : noone;
// 指向敌人的牌作用在选中的敌人身上，其他牌作用在前场敌人身上
var hit_enemy = (target_enemy != noone) ? target_enemy : front_enemy;
// 聚能：本角色使用的下一张技能牌额外结算 1 次
var repeat_n = 1;
var card_owner = card_get_owner_instance(released_id);

// 星火与燎原：每回合第一张初始牌视为合成强化一次
if (card_is_starter(released_id) && char_is_alive(card_owner)
&& starfire_ready && get_status(card_owner, StatusType.STARFIRE) > 0)
{
    card_double_effects(released_card);
    // 状态持续整个战斗；本回合触发后只关闭本回合的触发资格
    starfire_ready = false;
    state_card_vfx_trigger(card_owner, 23, 1.5);
}

// 保存初始牌本身的当前合成等级与效果，供女巫吟唱下一回合原样重放
var starter_replay_entry = card_entry_from_instance(released_card);

if (ctype == CardType.SKILL && char_is_alive(card_owner) && get_status(card_owner, StatusType.OVERCHARGE) > 0)
{
    clear_status(card_owner, StatusType.OVERCHARGE);
    repeat_n = 2;
}

// 冰寒·霜索：稍后选择霜落时，以拖拽指向的敌人作为冻结目标
if (released_id == 33) frost_chain_hit = hit_enemy;

repeat (repeat_n)
{
    card_play_effects(released_card, effect_target, hit_enemy);
}

// 冰寒·落雨：下一张霜落对其他敌人各重复一次
if (released_id == 3 && char_is_alive(card_owner)
&& get_status(card_owner, StatusType.FROST_RAIN) > 0)
{
    clear_status(card_owner, StatusType.FROST_RAIN);
    var frost_targets = copy_array(enemies);
    for (var fi = 0; fi < array_length(frost_targets); fi++)
    {
        if (instance_exists(frost_targets[fi]))
        {
            card_play_effects(released_card, effect_target, frost_targets[fi]);
        }
    }
}

// 女巫吟唱：每回合第一次打出初始牌，倒计时1后重放
var starter_owner_for_turn = card_get_owner(released_id);
var first_hand_starter_this_turn = card_is_starter(released_id)
    && starter_owner_for_turn > 0
    && !starter_played_this_turn[starter_owner_for_turn];
if (card_is_starter(released_id) && starter_owner_for_turn > 0)
{
    starter_played_this_turn[starter_owner_for_turn] = true;
}

if (first_hand_starter_this_turn && char_is_alive(card_owner)
&& get_status(card_owner, StatusType.WITCH_CHANT) > 0 && !witch_chant_used)
{
    witch_chant_used = true;
    countdown_add(card_get_owner(released_id), 1,
        [ { type: EffectType.REPLAY_STARTER, amount: 1, card_id: released_id, entry: starter_replay_entry } ], "女巫吟唱");
}

// 剑影：心羽每回合使用的第一张剑招额外结算一次。
if (ctype == CardType.ATTACK && attack_owner_n == 3
&& card_has_tag(released_id, CardTag.SWORD)
&& char_3.sword_shadow_active && !char_3.sword_shadow_used)
{
    char_3.sword_shadow_used = true;
    card_play_effects(released_card, effect_target, hit_enemy);
}

// 血沸：每使用一张攻击牌，本回合获得1点临时力量。
if (ctype == CardType.ATTACK && attack_owner_n == 3 && char_3.blood_boil_active)
    add_status(char_3, StatusType.TEMP_STRENGTH, 1);

// 尘的群星因你我而相连：每名友方角色每回合第一次使用攻击/技能牌，尘额外结算一次。
if (char_is_alive(char_2) && char_2.team_echo_active && (ctype == CardType.ATTACK || ctype == CardType.SKILL))
{
    var actor_id = card_get_owner(released_id);
    if (actor_id <= 0)
    {
        var actor_target = (target != noone) ? target : effect_target;
        if (actor_target == char_1) actor_id = 1;
        else if (actor_target == char_2) actor_id = 2;
        else if (actor_target == char_3) actor_id = 3;
        else if (actor_target == char_4) actor_id = 4;
    }

    if (actor_id > 0 && !team_echo_used[actor_id])
    {
        var has_modal = false;
        var echo_effects = card_current_effects(released_card);
        for (var ei = 0; ei < array_length(echo_effects); ei++)
        {
            var echo_effect = echo_effects[ei];
            if (echo_effect.type == EffectType.SCRY
            || echo_effect.type == EffectType.SELECT_HAND
            || echo_effect.type == EffectType.DISCOVER_OWN
            || echo_effect.type == EffectType.DISCOVER_LIST)
                has_modal = true;

            if (echo_effect.type == EffectType.CUSTOM
            && (echo_effect.action == "discard_choose" || echo_effect.action == "wish_discover"))
                has_modal = true;
        }

        team_echo_used[actor_id] = true;
        if (!has_modal)
            card_play_effects(released_card, effect_target, hit_enemy);
    }
}

// 星河相连：友方攻击后，尘向前场敌人投射星星。
if (ctype == CardType.ATTACK && char_is_alive(char_2) && char_2.star_bond_active
&& array_length(enemies) > 0 && instance_exists(enemies[0]))
{
    var bond_shot = instance_create_layer(char_2.x, char_2.y, "Instances", obj_star_projectile);
    bond_shot.target_enemy = enemies[0];
    bond_shot.damage = 5 + (char_2.star_damage_bonus_active ? 2 : 0);
    bond_shot.damage_type = DamageType.MAGIC;
}

// 参商：尘使用攻击牌后，令标记目标退至后场（标记持续两回合）。
if (ctype == CardType.ATTACK && released_id >= 101 && released_id <= 200
&& instance_exists(char_2.retreat_mark_target) && char_2.retreat_mark_turns > 0)
{
    send_enemy_to_back(char_2.retreat_mark_target);
}

// 为一万个心愿摘下星星：使用本回合抽到的牌后，把那张牌置入手牌。
if (wish_return_armed && released_id != 162
&& variable_instance_exists(released_card, "drawn_turn")
&& released_card.drawn_turn == turn_serial)
{
    wish_return_armed = false;
    if (array_length(hand) < max_hand_size)
    {
        var wish_card = card_spawn_from_entry(wish_return_entry, room_width * 0.5, room_height - 115);
        wish_card.is_dealing = true;
        hand[array_length(hand)] = wish_card;
    }
    else
    {
        discard_pile[array_length(discard_pile)] = wish_return_entry;
    }
}

// 星灭：使用后自身费用提高1点，并保存在弃牌堆记录中。
if (released_id == 134 && !card_is_exhaust(released_id) && array_length(discard_pile) > 0)
    discard_pile[array_length(discard_pile) - 1].cost = card_current_cost(released_card) + 1;

// 当前牌结算完毕后，以本次实际使用序列的最后一张牌作为连携判定基准。
combo_previous_card_id = (array_length(turn_played_ids) > 0)
    ? turn_played_ids[array_length(turn_played_ids) - 1] : released_id;

// 消耗牌不再瞬间消失：从手牌逻辑中移除后，保留实例播放燃烧退场。
if (card_is_exhaust(released_id))
{
    exhaust_card_start(released_card);
}
else if (instance_exists(released_card))
{
    with (released_card) instance_destroy();
}

// 心羽天赋：每使用一张攻击牌，获得1层血色；每6层触发失去2点体力并发现特殊剑招。
if (char_is_alive(char_3) && ctype == CardType.ATTACK && attack_owner_n == 3)
{
    add_status(char_3, StatusType.BLOOD, 1);
}

}
    }

    // 没打出（位置不够高或费用不足）都会回到手牌布局
    drag_card = noone;
}
}
// ---------------------------------
// 4. 手牌扇形排列
// ---------------------------------

// 抽到时消耗：先让牌完成飞入手牌的动画，并短暂停留展示，再结算效果并燃烧。
for (var draw_consume_i = array_length(hand) - 1; draw_consume_i >= 0; draw_consume_i--)
{
    var draw_consume_card = hand[draw_consume_i];
    if (!instance_exists(draw_consume_card)) continue;
    if (!variable_instance_exists(draw_consume_card, "draw_consume_pending")
    || !draw_consume_card.draw_consume_pending) continue;
    if (variable_instance_exists(draw_consume_card, "is_dealing") && draw_consume_card.is_dealing) continue;

    draw_consume_card.draw_consume_timer = max(0, draw_consume_card.draw_consume_timer - 1);
    if (draw_consume_card.draw_consume_timer <= 0)
    {
        var energy_loss = variable_instance_exists(draw_consume_card, "draw_consume_energy_loss")
            ? draw_consume_card.draw_consume_energy_loss : 0;
        var draw_after = variable_instance_exists(draw_consume_card, "draw_consume_draw_after")
            ? draw_consume_card.draw_consume_draw_after : 0;
        draw_consume_card.draw_consume_pending = false;

        if (energy_loss > 0) energy = max(energy - energy_loss, 0);
        remove_card_from_hand(draw_consume_card, true);
        if (draw_after > 0) draw_cards(draw_after);
    }
}

// 初始牌三合一：共鸣浮起 → 三牌汇聚化为能量 → 中心融合光爆。
// 动画完成前不删除任何牌，也不执行强化。
for (var merge_i = array_length(merge_sequences) - 1; merge_i >= 0; merge_i--)
{
    var seq = merge_sequences[merge_i];
    var progress = clamp((current_time - seq.start_time) / max(1, seq.duration), 0, 1);

    // 第一阶段：三张牌各自浮起，保持完整可见，建立共鸣。
    var float_t = clamp(progress / 0.25, 0, 1);
    var float_wave = sin(float_t * pi);
    
    // 第二阶段：三张牌向中心收束，逐渐缩小并化为能量。
    var converge_t = clamp((progress - 0.25) / 0.53, 0, 1);
    var converge_ease = 1 - power(1 - converge_t, 3);

    // 第三阶段：中心融合光爆，牌影完全融入光核。
    var flash_t = clamp((progress - 0.78) / 0.22, 0, 1);
    var flash_ease = flash_t * flash_t * (3 - 2 * flash_t);

    for (var merge_j = 0; merge_j < array_length(seq.cards); merge_j++)
    {
        var item = seq.cards[merge_j];
        var mc = item.card;
        if (!instance_exists(mc)) continue;

        var float_x = item.sx + sin(float_t * pi + merge_j * 2.1) * 5;
        var float_y = item.sy - 24 * float_wave;

        var converge_x = lerp(float_x, seq.center_x + (merge_j - 1) * 13 * (1 - converge_ease), converge_ease);
        var converge_y = lerp(float_y, seq.center_y, converge_ease);

        if (progress < 0.25)
        {
            mc.x = float_x;
            mc.y = float_y;
            mc.image_xscale = item.scale_x * (1 + 0.025 * float_wave);
            mc.image_yscale = item.scale_y * (1 + 0.025 * float_wave);
            mc.image_alpha = item.alpha;
        }
        else if (progress < 0.78)
        {
            mc.x = converge_x;
            mc.y = converge_y;
            var card_scale = lerp(1, 0.10, converge_ease);
            mc.image_xscale = item.scale_x * card_scale;
            mc.image_yscale = item.scale_y * card_scale;
            mc.image_alpha = lerp(item.alpha, 0.22, converge_ease);
        }
        else
        {
            mc.x = seq.center_x;
            mc.y = seq.center_y;
            var final_scale = lerp(0.10, 0.015, flash_ease);
            mc.image_xscale = item.scale_x * final_scale;
            mc.image_yscale = item.scale_y * final_scale;
            mc.image_alpha = 0.22 * (1 - flash_ease);
        }
    }

    if (progress >= 1)
    {
        // 只有完整播放完三阶段后，才真正移除另外两张牌并强化保留牌。
        for (var merge_k = 0; merge_k < array_length(seq.cards); merge_k++)
        {
            var finished_card = seq.cards[merge_k].card;
            if (!instance_exists(finished_card)) continue;
            if (finished_card != seq.best)
            {
                card_record_element_ember(finished_card.card_id);
                remove_card_from_hand(finished_card);
            }
        }

        if (instance_exists(seq.best))
        {
            seq.best.merge_anim_active = false;
            seq.best.image_alpha = 1;
            for (var restore_i = 0; restore_i < array_length(seq.cards); restore_i++)
            {
                if (seq.cards[restore_i].card == seq.best)
                {
                    seq.best.image_xscale = seq.cards[restore_i].scale_x;
                    seq.best.image_yscale = seq.cards[restore_i].scale_y;
                    break;
                }
            }
            seq.best.x = seq.center_x;
            seq.best.y = seq.center_y;
            card_double_effects(seq.best);
            if (seq.reading_bonus) seq.best.reading_bonus = true;
            seq.best.merge_fx_start_time = current_time;
            seq.best.merge_fx_duration = 420;
        }
        array_delete(merge_sequences, merge_i, 1);
    }
}

var count = array_length(hand);

if (count > 0)
{
    var center_x = room_width * 0.5;
    var base_y = room_height - 115;
    var card_spacing = 90;
    var fan_height = 45;
    var max_angle = 20;

    for (var i = 0; i < count; i++)
    {
        var card = hand[i];

        if (!instance_exists(card))
        {
            continue;
        }

        // 合成动画期间由动画队列接管位置和缩放。
        if (variable_instance_exists(card, "merge_anim_active") && card.merge_anim_active)
            continue;

        // 被拖动的牌不参与自动排列
        if (card == drag_card)
        {
            continue;
        }

        // 保存卡牌原始缩放比例
        if (!variable_instance_exists(card, "hand_base_xscale"))
        {
            card.hand_base_xscale = card.image_xscale;
            card.hand_base_yscale = card.image_yscale;
        }

        var t = 0;

        if (count > 1)
        {
            t = (i / (count - 1)) * 2 - 1;
        }

        var target_x = center_x
            + (i - (count - 1) * 0.5) * card_spacing;

        var target_y = base_y
            - (1 - abs(t)) * fan_height;

        if (selection_active && selection_has(card)) target_y -= 35;

        var target_angle = -t * max_angle;

        // 收起手牌
        if (hand_collapsed)
        {
            target_x = collapsed_x + i * 2;
            target_y = collapsed_y - i * 2;
            target_angle = 0;
        }

        // 记录"静止位置"（不含悬停上浮），悬停检测用
			card.rest_x = target_x;
			card.rest_y = target_y;

		var target_scale = hand_collapsed
		 ? collapsed_scale
			: 1;

// 悬停：上浮并略微放大
			if (card == hover_card)
			{
		  target_y -= hover_raise;
		 target_scale = hover_scale;
		}

            // 抽到时消耗的牌完成飞入后，单独浮到手牌上方展示，像一次揭示/释放。
            if (!card.is_dealing
            && variable_instance_exists(card, "draw_consume_pending")
            && card.draw_consume_pending)
            {
                target_y -= 48;
                target_scale = 1.14;
                target_angle = 0;
                card.depth = -9000;
            }


        // 抽牌动画：从牌堆飞出，沿弧线进入手牌，并在落位时轻微回弹。
        if (card.is_dealing && variable_instance_exists(card, "deal_start_x"))
        {
            card.deal_progress = min(1, card.deal_progress + 1 / max(1, card.deal_duration));
            var deal_t = card.deal_progress;
            var deal_ease = deal_t * deal_t * (3 - 2 * deal_t);
            var deal_arc = sin(deal_t * 3.14159) * 76;

            card.x = lerp(card.deal_start_x, target_x, deal_ease);
            card.y = lerp(card.deal_start_y, target_y, deal_ease) - deal_arc;
            card.image_angle = target_angle + sin(deal_t * 3.14159) * 9;
            var deal_scale = 0.88 + 0.12 * deal_ease;
            if (variable_instance_exists(card, "resonance_deal") && card.resonance_deal)
            {
                deal_scale = 0.12 + 0.88 * deal_ease;
                if (deal_t >= 1) card.resonance_deal = false;
            }
            card.image_xscale = card.hand_base_xscale * deal_scale;
            card.image_yscale = card.hand_base_yscale * deal_scale;

            if (deal_t >= 1)
            {
                card.is_dealing = false;
                card.x = target_x;
                card.y = target_y;
                card.image_angle = target_angle;
                card.image_xscale = card.hand_base_xscale * target_scale;
                card.image_yscale = card.hand_base_yscale * target_scale;
            }
        }
        else
        {
            // 普通手牌使用原有的平滑归位。
            card.x = lerp(card.x, target_x, 0.18);
            card.y = lerp(card.y, target_y, 0.18);
            card.image_angle = lerp(card.image_angle, target_angle, 0.18);
        }

        card.image_xscale = lerp(
            card.image_xscale,
            card.hand_base_xscale * target_scale,
            0.18
        );

        card.image_yscale = lerp(
            card.image_yscale,
            card.hand_base_yscale * target_scale,
            0.18
        );

        if (point_distance(
            card.x,
            card.y,
            target_x,
            target_y
        ) < 0.8)
        {
            card.x = target_x;
            card.y = target_y;
        }

        card.depth = -i;
    }
}
// ---------------------------------
// 5. 角色站位排列
// ---------------------------------

if (front_char != noone && instance_exists(front_char))
{
    front_char.x = lerp(front_char.x, front_x, 0.18);
    front_char.y = lerp(front_char.y, front_y, 0.18);
}

for (var b = 0; b < array_length(back_chars); b++)
{
    var bc = back_chars[b];

    if (instance_exists(bc))
    {
        bc.x = lerp(bc.x, back_slot_x[b], 0.18);
        bc.y = lerp(bc.y, back_slot_y[b], 0.18);
    }
}
// 上场计时：角色从后场走到前场期间，攻击特效先不开始
for (var ap_i = 1; ap_i <= 4; ap_i++)
{
    var ap_char = variable_instance_get(id, "char_" + string(ap_i));
    if (instance_exists(ap_char) && variable_instance_exists(ap_char, "approach_timer") && ap_char.approach_timer > 0)
        ap_char.approach_timer -= 1;
}

// 阵亡的角色：第 1 个在后场下方，第 2 个在后场上方
for (var di = 0; di < array_length(dead_chars); di++)
{
    var dc = dead_chars[di];

    if (!instance_exists(dc)) continue;

    var dslot = max(1 - di, 0);

    dc.x = lerp(dc.x, back_slot_x[dslot], 0.18);
    dc.y = lerp(dc.y, back_slot_y[dslot], 0.18);
}
// 敌人站位排列（下标 0 = 前场，1 = 后场上方，2 = 后场下方）
for (var ei = 0; ei < array_length(enemies); ei++)
{
    var en = enemies[ei];

    if (instance_exists(en))
    {
        var eslot = ei < array_length(training_slots) ? training_slots[ei] : ei;
        en.x = lerp(en.x, enemy_slot_x[eslot], 0.18);
        en.y = lerp(en.y, enemy_slot_y[eslot], 0.18);
    }
}
