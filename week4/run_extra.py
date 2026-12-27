"""
Extra sandbox runs for the Week 4 report:
  1. isolation matrix: each bug alone (which tests detect it)
  2. trace output (variables like in a debugger) before and after the fixes
Usage: python3 run_extra.py <work_dir>
"""
import os, re, shutil, subprocess, sys, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from gen_bugs import make_pricing, make_billing
work = os.path.abspath(sys.argv[1]); SRC_CLASSES = os.path.join(HERE, "..", "src", "classes")
def build(active, test_files):
    src = os.path.join(work, "src"); shutil.rmtree(src, ignore_errors=True); os.makedirs(src)
    for f in ("zcx_soms_error.clas.abap", "zcl_soms_order_service.clas.abap", "zcl_soms_data_loader.clas.abap"): shutil.copy(os.path.join(SRC_CLASSES, f), src)
    for f in os.listdir(os.path.join(work, "tables_xml")): shutil.copy(os.path.join(work, "tables_xml", f), src)
    for f in test_files: shutil.copy(os.path.join(HERE, "tests", f), src)
    open(os.path.join(src, "zcl_soms_pricing.clas.abap"), "w").write(make_pricing(active))
    open(os.path.join(src, "zcl_soms_billing_run.clas.abap"), "w").write(make_billing(active))
    shutil.rmtree(os.path.join(work, "output"), ignore_errors=True)
    t = subprocess.run("npx abap_transpile abap_transpile.json", shell=True, cwd=work, capture_output=True, text=True)
    if "check_syntax" in t.stdout: raise SystemExit("syntax error: " + t.stdout[-400:])
    r = subprocess.run("node output/index.mjs --keep-going", shell=True, cwd=work, capture_output=True, text=True)
    return re.sub(r"(?<!\n)(ZCL_SOMS_[A-Z0-9]+: running)", r"\n\1", r.stdout + r.stderr)
W4 = ("zcl_soms_week4.clas.abap", "zcl_soms_week4.clas.testclasses.abap")
TR = ("zcl_soms_trace.clas.abap", "zcl_soms_trace.clas.testclasses.abap")
iso = {}
for b in range(1, 10):
    out = build({b}, W4)
    iso[b] = re.findall(r"running ltcl_week4->(\w+), FAILED", out); print("only B%d ->" % b, iso[b])
json.dump(iso, open(os.path.join(HERE, "logs", "isolation_matrix.json"), "w"), indent=1)
for name, active in (("trace_before_fix", set(range(1, 10))), ("trace_after_fix", set())):
    out = build(active, TR)
    lines = [l for l in out.split("\n") if l.strip() and not l.startswith("<ref") and not l.startswith("    at ") and "running ltcl_trace" not in l and not l.startswith("  ") and not l.startswith("}")]
    open(os.path.join(HERE, "logs", name + ".txt"), "w").write("\n".join(lines) + "\n"); print(name, len(lines), "lines")
