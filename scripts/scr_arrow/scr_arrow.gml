/// scr_arrow
/// 画一条从 (_x0,_y0) 弯向 (_x2,_y2) 的箭头：深色描边 + 彩色主体 + 亮色芯

function draw_target_arrow(_x0, _y0, _x2, _y2, _col)
{
    var head_len = 32;
    var head_w = 18;
    var steps = 30;

    // 曲线控制点：取两端中间，并向上抬高，让箭头向上弯
    var x1 = (_x0 + _x2) * 0.5;
    var y1 = min(_y0, _y2) - 140;

    // 曲线只计算一次，之后分别绘制描边、主体和亮芯
    var path_x = [_x0];
    var path_y = [_y0];

    for (var k = 1; k <= steps; k++)
    {
        var t = k / steps;
        var bx = sqr(1 - t) * _x0 + 2 * (1 - t) * t * x1 + sqr(t) * _x2;
        var by = sqr(1 - t) * _y0 + 2 * (1 - t) * t * y1 + sqr(t) * _y2;

        if (point_distance(bx, by, _x2, _y2) < head_len) break;

        array_push(path_x, bx);
        array_push(path_y, by);
    }

    var last = array_length(path_x) - 1;
    var px = path_x[last];
    var py = path_y[last];
    var dir = point_direction(px, py, _x2, _y2);
    var base_x = _x2 - lengthdir_x(head_len, dir);
    var base_y = _y2 - lengthdir_y(head_len, dir);

    // 箭头头部三个顶点
    var dir2 = point_direction(base_x, base_y, _x2, _y2);
    var lx = base_x + lengthdir_x(head_w, dir2 + 90);
    var ly = base_y + lengthdir_y(head_w, dir2 + 90);
    var rx = base_x + lengthdir_x(head_w, dir2 - 90);
    var ry = base_y + lengthdir_y(head_w, dir2 - 90);

    // 三层：深色描边 → 彩色主体 → 亮色芯
    for (var pass = 0; pass < 3; pass++)
    {
        var lw = (pass == 0) ? 13 : ((pass == 1) ? 8 : 2);
        var grow = (pass == 0) ? 4 : 0;

        draw_set_color((pass == 0) ? UI_BG_DEEP : ((pass == 1) ? _col : c_white));

        for (var p = 1; p < array_length(path_x); p++)
        {
            draw_line_width(path_x[p - 1], path_y[p - 1], path_x[p], path_y[p], lw);
        }

        draw_line_width(px, py, base_x, base_y, lw);

        // 头部：描边层画大一圈；亮芯只走线，不填头部
        if (pass < 2)
        {
            draw_triangle(_x2 + lengthdir_x(grow, dir2), _y2 + lengthdir_y(grow, dir2),
                lx + lengthdir_x(grow, dir2 + 90), ly + lengthdir_y(grow, dir2 + 90),
                rx + lengthdir_x(grow, dir2 - 90), ry + lengthdir_y(grow, dir2 - 90), false);
        }
    }

    draw_set_color(c_white);
}
