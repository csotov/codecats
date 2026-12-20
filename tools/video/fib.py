"""La colonia de Fibonacci — video horizontal 16:9 para CodeCats.

Escenas sincronizadas con la narración (líneas l0..l10 de Jorge):
b1 6.7  hook       | b5 52.5 recursión y repeticiones
b2 17.1 regla      | b6 61.0 100M llamadas / TLE
b3 27.6 cinta suma | b7 81.9  cinta iterativa
b4 35.2 fórmula    | b8 92.8  moraleja · b9 98.5 cierre
"""
from manim import (
    DOWN, LEFT, RIGHT, UP, BLUE, GOLD, GREEN, PI, RED, TEAL, WHITE,
    Circle, FadeIn, FadeOut, Group, Indicate, Line, Polygon, RoundedRectangle,
    Scene, Square, Text, VGroup, Write,
)

BG = "#0B1026"
GOLDX = "#FFD86B"
CYAN = "#4DC8FF"
GREENX = "#B6FF3D"
PINK = "#FF6B9A"
MONO = "JetBrains Mono"

# Fin de cada escena en segundos (narración + pausas de 0.35 s).
B = [6.7, 17.1, 27.6, 35.2, 52.5, 61.0, 81.9, 92.8, 98.5]


def cat(color=PINK, scale=1.0):
    """Gatito geométrico: cabeza, orejas, ojos y cola."""
    head = Circle(radius=0.32, fill_color=color, fill_opacity=1,
                  stroke_color=color)
    earl = Polygon([-0.30, 0.20, 0], [-0.34, 0.52, 0], [-0.06, 0.30, 0],
                   fill_color=color, fill_opacity=1, stroke_color=color)
    earr = Polygon([0.30, 0.20, 0], [0.34, 0.52, 0], [0.06, 0.30, 0],
                   fill_color=color, fill_opacity=1, stroke_color=color)
    eye_l = Circle(radius=0.045, fill_color=WHITE, fill_opacity=1,
                   stroke_width=0).move_to([-0.12, 0.05, 0])
    eye_r = Circle(radius=0.045, fill_color=WHITE, fill_opacity=1,
                   stroke_width=0).move_to([0.12, 0.05, 0])
    tail = Line([0.30, -0.28, 0], [0.62, 0.05, 0], stroke_color=color,
                stroke_width=8)
    g = VGroup(tail, head, earl, earr, eye_l, eye_r)
    return g.scale(scale)


def cell(txt, color=CYAN, side=0.85, font=44):
    box = Square(side_length=side, stroke_color=color, stroke_width=3,
                 fill_color=BG, fill_opacity=1)
    t = Text(str(txt), font=MONO, font_size=font, color=WHITE)
    t.move_to(box)
    return VGroup(box, t)


class T:
    """Tiempos: play acumula y wait_to espera hasta el fin de la escena."""

    def __init__(self, scene):
        self.scene = scene
        self.t = 0.0

    def play(self, *args, run_time=1.0, **kw):
        self.scene.play(*args, run_time=run_time, **kw)
        self.t += run_time

    def wait_to(self, target):
        d = target - self.t
        if d > 0.1:
            self.scene.wait(d)
        self.t = max(self.t, target)


class Colonia(Scene):
    def construct(self):
        self.camera.background_color = BG
        t = T(self)

        # ---- S1 hook (0 - 6.7): colonia de gatos -------------------------
        title = Text("La colonia de Fibonacci", font=MONO, font_size=54,
                     color=GOLDX)
        title.to_edge(UP, buff=0.7)
        t.play(Write(title), run_time=2.0)
        cats = Group()
        for i, x in enumerate([-4, -2, 0, 2, 4]):
            c = cat([PINK, CYAN, GREENX, GOLDX, PINK][i], 1.0)
            c.move_to([x, -0.5, 0])
            cats.add(c)
            t.play(FadeIn(c, scale=0.4), run_time=0.55)
        t.wait_to(B[0])

        # ---- S2 regla (6.7 - 17.1): mes 1 = 1, mes 2 = 1 ----------------
        t.play(FadeOut(cats), FadeOut(title), run_time=0.8)
        rule = Text("cada mes = los dos meses\nanteriores sumados",
                    font=MONO, font_size=36, color=WHITE)
        rule.to_edge(UP, buff=0.9)
        t.play(Write(rule), run_time=2.5)
        tape = VGroup(cell(1), cell(1))
        tape.arrange(RIGHT, buff=0.35).move_to([0, -0.4, 0])
        lbl1 = Text("mes 1", font=MONO, font_size=26, color=CYAN)
        lbl1.next_to(tape[0], DOWN, buff=0.25)
        lbl2 = Text("mes 2", font=MONO, font_size=26, color=CYAN)
        lbl2.next_to(tape[1], DOWN, buff=0.25)
        t.play(FadeIn(tape[0]), Write(lbl1), run_time=1.4)
        t.play(FadeIn(tape[1]), Write(lbl2), run_time=1.4)
        t.wait_to(B[1])

        # ---- S3 cinta (17.1 - 27.6): 1 1 2 3 5 8 13 ---------------------
        vals = [2, 3, 5, 8, 13]
        for v in vals:
            c = cell(v, color=GOLDX if v in (2, 3) else CYAN)
            tape.add(c)
            tape.arrange(RIGHT, buff=0.35).move_to([0, -0.4, 0])
            t.play(FadeIn(c, shift=RIGHT * 0.6), run_time=0.7)
        # 2 + 3 = 5
        for (i, j, k) in [(0, 1, 2), (2, 3, 4), (3, 4, 5), (4, 5, 6)]:
            a, b2, r = tape[i], tape[j], tape[k]
            t.play(Indicate(a, color=GOLDX, scale_factor=1.25),
                   Indicate(b2, color=GOLDX, scale_factor=1.25), run_time=0.8)
            t.play(Indicate(r, color=GREENX, scale_factor=1.4), run_time=0.7)
        t.wait_to(B[2])

        # ---- S4 fórmula (27.6 - 35.2) -----------------------------------
        t.play(FadeOut(tape), FadeOut(lbl1), FadeOut(lbl2), FadeOut(rule),
               run_time=0.8)
        f1 = Text("f(n)", font=MONO, font_size=72, color=GOLDX)
        eq = Text("=", font=MONO, font_size=72, color=WHITE)
        f2 = Text("f(n-1)", font=MONO, font_size=72, color=CYAN)
        plus = Text("+", font=MONO, font_size=72, color=WHITE)
        f3 = Text("f(n-2)", font=MONO, font_size=72, color=PINK)
        formula = VGroup(f1, eq, f2, plus, f3).arrange(RIGHT, buff=0.35)
        formula.move_to([0, 0.2, 0])
        for piece in (f1, eq, f2, plus, f3):
            t.play(Write(piece), run_time=0.8)
        sub = Text("los dos anteriores, sumados", font=MONO, font_size=32,
                   color=GREENX)
        sub.next_to(formula, DOWN, buff=0.6)
        t.play(FadeIn(sub), run_time=0.9)
        t.wait_to(B[3])

        # ---- S5 recursión (35.2 - 52.5): árbol y repeticiones ------------
        t.play(FadeOut(formula), FadeOut(sub), run_time=0.8)
        # Árbol real de f(5): cada nodo llama a f(n-1) y f(n-2).
        spec = [
            ('5', 'f(5)', 0.0, 1.9, None),
            ('4', 'f(4)', -3.0, 0.7, '5'),
            ('3a', 'f(3)', 3.0, 0.7, '5'),
            ('3b', 'f(3)', -4.8, -0.5, '4'),
            ('2a', 'f(2)', -1.7, -0.5, '4'),
            ('2b', 'f(2)', 1.6, -0.5, '3a'),
            ('1a', 'f(1)', 4.4, -0.5, '3a'),
            ('2c', 'f(2)', -5.7, -1.7, '3b'),
            ('1b', 'f(1)', -3.9, -1.7, '3b'),
            ('1c', 'f(1)', -2.6, -1.7, '2a'),
            ('0a', 'f(0)', -0.8, -1.7, '2a'),
            ('1d', 'f(1)', 0.9, -1.7, '2b'),
            ('0b', 'f(0)', 2.5, -1.7, '2b'),
        ]
        pos = {k: [x, y, 0] for k, _, x, y, _ in spec}
        nodes = {}
        edges = []
        first = True
        for k, name, x, y, parent in spec:
            n = Text(name, font=MONO, font_size=34, color=WHITE)
            n.move_to(pos[k])
            circ = Circle(radius=0.52, stroke_color=CYAN, stroke_width=3,
                          fill_color=BG, fill_opacity=1)
            circ.move_to(pos[k])
            g = VGroup(circ, n)
            nodes[k] = g
            rt = 0.9 if first else 0.65
            first = False
            if parent is not None:
                e = Line(pos[parent], pos[k], stroke_color=WHITE,
                         stroke_width=2)
                edges.append(e)
                t.play(FadeIn(g, scale=0.5), Write(e), run_time=rt)
            else:
                t.play(FadeIn(g, scale=0.5), run_time=rt)
        # Los repetidos brillan en rojo: f(3) sale 2 veces, f(2) tres.
        for k in ['3b', '2a', '2b', '2c']:
            t.play(Indicate(nodes[k], color=RED, scale_factor=1.35),
                   run_time=0.55)
        warn = Text("¡se calcula lo mismo\nmuchas veces!", font=MONO,
                    font_size=38, color=RED)
        warn.to_edge(DOWN, buff=0.7)
        t.play(Write(warn), run_time=1.6)
        t.wait_to(B[4])

        # ---- S6 TLE (52.5 - 61.0) ----------------------------------------
        t.play(FadeOut(Group(*nodes.values(), *edges, warn)), run_time=0.8)
        big = Text("+100.000.000", font=MONO, font_size=80, color=RED)
        big.move_to([0, 1.2, 0])
        cap = Text("llamadas con n = 40", font=MONO, font_size=36,
                   color=WHITE)
        cap.next_to(big, DOWN, buff=0.35)
        t.play(Write(big), run_time=1.4)
        t.play(FadeIn(cap), run_time=0.8)
        stamp = RoundedRectangle(corner_radius=0.25, width=7.4, height=1.5,
                                 stroke_color=RED, stroke_width=6,
                                 fill_color=RED, fill_opacity=0.25)
        stamp.rotate(-0.12).move_to([0, -1.5, 0])
        stxt = Text("TIEMPO AGOTADO", font=MONO, font_size=44, color=RED)
        stxt.move_to(stamp)
        t.play(FadeIn(stamp, scale=1.4), Write(stxt), run_time=1.2)
        t.wait_to(B[5])

        # ---- S7 cinta iterativa (61.0 - 81.9) -----------------------------
        t.play(FadeOut(big), FadeOut(cap), FadeOut(stamp), FadeOut(stxt),
               run_time=0.8)
        fibv = [0, 1, 1, 2, 3, 5, 8]
        tape = VGroup(*[cell(v) for v in fibv])
        tape.arrange(RIGHT, buff=0.3).move_to([0, 0.1, 0])
        for c in tape[:2]:
            t.play(FadeIn(c), run_time=0.8)
        wa = Text("a", font=MONO, font_size=34, color=CYAN)
        wb = Text("b", font=MONO, font_size=34, color=GOLDX)
        wa.next_to(tape[0], UP, buff=0.28)
        wb.next_to(tape[1], UP, buff=0.28)
        t.play(Write(wa), Write(wb), run_time=0.7)
        steps = Text("pasos: n", font=MONO, font_size=34, color=GREENX)
        steps.to_edge(DOWN, buff=0.8)
        t.play(FadeIn(steps), run_time=0.7)
        for i in range(2, 7):
            t.play(Indicate(tape[i - 2], color=CYAN, scale_factor=1.2),
                   Indicate(tape[i - 1], color=GOLDX, scale_factor=1.2),
                   run_time=0.8)
            t.play(FadeIn(tape[i], shift=RIGHT * 0.5), run_time=0.9)
            wa.next_to(tape[i - 1], UP, buff=0.28)
            wb.next_to(tape[i], UP, buff=0.28)
            t.play(wa.animate, wb.animate, run_time=0.6)
        t.wait_to(B[6])

        # ---- S8 moraleja (81.9 - 92.8) ------------------------------------
        t.play(FadeOut(tape), FadeOut(wa), FadeOut(wb), FadeOut(steps),
               run_time=0.8)
        cardl = RoundedRectangle(corner_radius=0.2, width=5.6, height=2.6,
                                 stroke_color=CYAN, stroke_width=4,
                                 fill_color=BG, fill_opacity=1)
        cardl.move_to([-3.3, 0.3, 0])
        tl = Text("recursión\n= pensar la idea", font=MONO, font_size=34,
                  color=CYAN, line_spacing=1.2)
        tl.move_to(cardl)
        cardr = RoundedRectangle(corner_radius=0.2, width=5.6, height=2.6,
                                 stroke_color=GREENX, stroke_width=4,
                                 fill_color=BG, fill_opacity=1)
        cardr.move_to([3.3, 0.3, 0])
        tr = Text("cinta y DP\n= correr rápido", font=MONO, font_size=34,
                  color=GREENX, line_spacing=1.2)
        tr.move_to(cardr)
        t.play(FadeIn(cardl), Write(tl), run_time=1.6)
        t.play(FadeIn(cardr), Write(tr), run_time=1.6)
        dpt = Text("DP: recursión que recuerda", font=MONO, font_size=32,
                   color=GOLDX)
        dpt.to_edge(DOWN, buff=1.0)
        t.play(FadeIn(dpt), run_time=1.2)
        t.wait_to(B[7])

        # ---- S9 cierre (92.8 - 98.5) --------------------------------------
        t.play(FadeOut(cardl), FadeOut(tl), FadeOut(cardr), FadeOut(tr),
               FadeOut(dpt), run_time=0.7)
        end = Text("¡A programar!", font=MONO, font_size=64, color=GOLDX)
        end.move_to([0, 0.9, 0])
        c = cat(PINK, 1.5).move_to([0, -1.0, 0])
        t.play(Write(end), run_time=1.4)
        t.play(FadeIn(c, scale=0.4), run_time=0.8)
        t.wait_to(B[8])
        self.play(FadeOut(end), FadeOut(c), run_time=0.8)
