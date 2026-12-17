#!/usr/bin/env python3
"""Builds docs/index.html from real `bocage make` output. usage: tools/site.py STATS.json OAK.json  (stats: name -> kind,h,w,t,lod_m)"""
import json, html, sys
stats = json.load(open(sys.argv[1])); oak = json.dumps(json.load(open(sys.argv[2])), separators=(",", ":"))
order = [("tree", "oak birch poplar pine spruce dead"), ("rock", "boulder mossy slab spire pebble"), ("bush", "shrub thorn")]
def n(v): return "{:,}".format(v)
cards = ""
for kind, names in order:
    for nm in names.split():
        s = stats[nm]; t = s["t"]
        cards += ('<article class="m"><img src="gallery/%s.jpg" width="480" height="480" loading="lazy" alt="%s, a low-poly %s made by bocage">'
                  '<div><h3>%s <span>%s</span></h3><p>%s m tall, %s m wide</p><p class="t"><b>%s</b> / %s / %s triangles</p></div></article>\n'
                  % (nm, nm, kind, nm, kind, s["h"], s["w"], n(t[0]), n(t[1]), n(t[2])))
page = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>bocage: trees, bushes and rocks for your game, from a few lines of text</title>
<meta name="description" content="Free (MIT) command-line tool that writes low-poly glTF trees, bushes and rocks from a few lines of text: three levels of detail, vertex colours and a wind weight per vertex. One small native binary.">
<link rel="icon" href="favicon.svg" type="image/svg+xml"><link rel="apple-touch-icon" href="apple-touch-icon.png">
<meta property="og:type" content="website"><meta property="og:title" content="bocage: trees, bushes and rocks for your game, from a few lines of text"><meta property="og:description" content="Free (MIT) tool that writes low-poly glTF trees, bushes and rocks, with levels of detail and wind weights."><meta property="og:url" content="https://javimosch.github.io/bocage/"><meta property="og:image" content="https://javimosch.github.io/bocage/og.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#12503c">
<style>
:root{--paper:#f4f3ec;--card:#fff;--ink:#0f211b;--ink2:#3b4f47;--line:#dbe0d8;--green:#12503c;--mint:#8fe3bd;--coral:#ff5d3b}
*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font:16.5px/1.6 system-ui,"Segoe UI",sans-serif}
.w{max-width:1040px;margin:0 auto;padding:0 22px}
header{display:flex;gap:30px;align-items:center;padding-top:52px;flex-wrap:wrap}
header img{width:132px;height:132px;flex:none}
h1{font-size:clamp(46px,8vw,72px);line-height:1;margin:0 0 8px;letter-spacing:-.035em}
.lead{font-size:20px;color:var(--ink2);margin:0 0 18px;max-width:34em}
h2{margin:60px 0 14px;font-size:30px;letter-spacing:-.02em}
a{color:var(--green)}.btn{display:inline-block;background:var(--green);color:#fff;text-decoration:none;font-weight:700;padding:11px 19px;border-radius:9px;margin:0 10px 8px 0}.btn.o{background:none;color:var(--green);box-shadow:inset 0 0 0 1.5px var(--green)}
.note{border-left:5px solid var(--coral);background:var(--card);padding:14px 18px;border-radius:8px;margin:26px 0 0}
.hero{width:100%;height:auto;border-radius:16px;display:block;margin-top:26px;background:#9ebde0}
video{width:100%;border-radius:16px;display:block;background:#9ebde0}
.cap{color:var(--ink2);font-size:15px;margin:8px 2px 0}
pre{background:var(--ink);color:#dcece4;padding:20px;border-radius:14px;overflow-x:auto;font-size:13.5px;line-height:1.55}code{font-family:ui-monospace,Menlo,Consolas,monospace}
.two{display:grid;grid-template-columns:1fr 1fr;gap:18px}.two>*{min-width:0}
.gal{display:grid;grid-template-columns:repeat(auto-fill,minmax(228px,1fr));gap:16px}
.m{background:var(--card);border:1px solid var(--line);border-radius:16px;overflow:hidden}.m img{width:100%%;height:auto;display:block;background:#9ebde0}
.m div{padding:12px 16px 16px}.m h3{margin:0;font-size:20px;display:flex;justify-content:space-between;align-items:baseline}.m h3 span{font:600 12px ui-monospace,monospace;color:var(--green);background:#dff3e8;border-radius:6px;padding:3px 7px}
.m p{margin:2px 0 0;color:var(--ink2);font-size:14.5px}.m p.t{font-family:ui-monospace,monospace;font-size:13px;color:var(--ink)}
.g{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:16px}.card{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:18px}.card h3{margin:0 0 4px}.card p{margin:0;color:var(--ink2)}
ul.l{padding-left:20px}ul.l li{margin:6px 0}
footer{margin:70px 0 36px;font-size:14.5px;color:var(--ink2)}
@media(max-width:760px){.two{grid-template-columns:1fr}header img{width:96px;height:96px}}
@media(prefers-reduced-motion:reduce){video{display:none}.novid{display:block!important}}
.novid{display:none}
</style></head><body><div class="w">
<header><img src="icon.svg" alt="bocage: a faceted pine, a rock and two wind lines"><div><h1>bocage</h1>
<p class="lead">Trees, bushes and rocks for your game, from a few lines of text. One small native binary writes low-poly glTF models with levels of detail and a wind weight on every vertex.</p>
<a class="btn" href="https://github.com/javimosch/bocage/releases/latest">Download</a><a class="btn o" href="https://github.com/javimosch/bocage">GitHub</a></div></header>
<p class="note"><strong>Experimental (0.1).</strong> MIT licence. The binary is Linux x86-64; the models are plain glTF 2.0 and open anywhere. Rendered and checked in Godot 4.7 on one machine; not benchmarked in a game yet.</p>
<img class="hero" src="trees.jpg" width="1800" height="600" alt="Six trees made by bocage: birch, dead tree, oak, pine, poplar and spruce">
<p class="cap">Six of the thirteen presets, straight from <code>bocage make</code>, lit by a Godot sun. No textures: the colours are vertex colours.</p>

<h2>In the wind</h2>
<video autoplay muted loop playsinline preload="metadata" poster="trees.jpg" aria-label="Six low-poly trees swaying in the wind in Godot"><source src="wind.webm" type="video/webm"><source src="wind.mp4" type="video/mp4"></video>
<p class="cap">Every vertex carries a sway weight, 0 at the root to 1 at the tips. The sample shader <code>bocage.gdshader</code> turns it into motion; this clip is that shader at 0.45 m.</p>

<h2>Thirteen presets</h2>
<p>Each model comes in three levels of detail. The triangle counts below are full / lod1 / lod2, read from <code>bocage make</code>.</p>
<div class="gal">
""" + cards + """</div>

<h2>Use</h2>
<pre><code>curl -fsSLO https://github.com/javimosch/bocage/releases/latest/download/bocage-linux-x86_64
chmod +x bocage-linux-x86_64 &amp;&amp; ./bocage-linux-x86_64 install

printf 'tree oak\\nrock mossy\\nbush shrub\\n' &gt; grove.bg
bocage make grove.bg --out models --variants 4
bocage presets      # what is built in
bocage guide        # every key, as JSON</code></pre>
<div class="two"><pre><code># your own variant of a preset
tree autumn
  preset oak
  height 11
  color 0.7 0.3 0.1   # foliage, sRGB
  bark 0.3 0.2 0.15
  seed 5</code></pre>
<pre style="white-space:pre-wrap;word-break:break-all"><code>$ bocage make one.bg --out m
"""+html.escape(oak)+"""</code></pre></div>
<p>The output is JSON on stdout, errors are typed JSON with an exit code, and <code>guide</code> and <code>help-json</code> are embedded in the binary: made to be driven by a coding agent as well as by you.</p>

<h2>What is in the files</h2><div class="g">
<div class="card"><h3>Three levels</h3><p><code>NAME.glb</code>, <code>NAME.lod1.glb</code>, <code>NAME.lod2.glb</code>: about a quarter of the triangles per step. The JSON suggests switch distances.</p></div>
<div class="card"><h3>Vertex colours</h3><p><code>COLOR_0</code> is the albedo (linear). One mesh and one material per file, flat shaded, no textures.</p></div>
<div class="card"><h3>Wind weight</h3><p><code>TEXCOORD_0.x</code> grows from the root to the tips; <code>.y</code> is a random number per shape, so neighbours do not sway in step.</p></div>
<div class="card"><h3>Same text, same bytes</h3><p>A file and a seed give the same models every time. <code>--variants N</code> writes N versions with other seeds.</p></div></div>

<h2>In Godot</h2>
<p>Godot does not use vertex colours as albedo by itself. Give the model's material <code>godot/bocage.gdshader</code> (in <code>bocage-extras.tar.gz</code>): it reads the colour and sways each vertex by its weight. To look at a folder of models, the same archive has a small viewer project.</p>
<pre><code>godot --path godot --write-movie out.png --fixed-fps 10 --quit-after 4 -- models 3 0.35
#                                                                       dir lods wind</code></pre>
<p class="novid">(Video hidden because your system asks for reduced motion.)</p>

<h2>Limits</h2>
<ul class="l"><li>Stylised low poly. Foliage is clusters of faceted blobs, not leaves: no alpha cards, no textures.</li>
<li>The poplar is a column of leaf clusters and still rough; the lowest level of detail is deliberately crude.</li>
<li>Only rendered in Godot 4.7; nothing has been measured for frame cost.</li></ul>

<footer>MIT licence. From <a href="https://machin-technologies.intrane.fr/">Machin Technologies</a>, next to <a href="https://javimosch.github.io/opengrass/">OpenGrass</a> (the grass) and <a href="https://javimosch.github.io/machin-texgen/">machin-texgen</a> (materials). Written in <a href="https://github.com/javimosch/machin">machin</a>. This page loads nothing from other sites.</footer>
</div></body></html>
"""
open("docs/index.html", "w").write(page.replace("%%", "%"))
print(len(page), "bytes")
