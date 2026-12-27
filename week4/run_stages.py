"""
Runs the Week 4 test suite against the buggy code and after each fix (stage by stage).
Needs the sandbox setup of tests/sandbox (Node.js, abaplint transpiler, SQLite).
Usage: python3 run_stages.py <work_dir_with_node_modules_and_config>
Writes stage logs to week4/logs/.
"""
import os, re, shutil, subprocess, sys, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from gen_bugs import make_pricing, make_billing
work = os.path.abspath(sys.argv[1])
os.makedirs(os.path.join(HERE, "logs"), exist_ok=True)
SRC_CLASSES = os.path.join(HERE, "..", "src", "classes")
STAGES = [("Stage 0: original problematic code (B1-B9 present)", set(range(1, 10)))]
fix_order = [1, 2, 3, 4, 5, 6, 7, 8, 9]
bugs = set(range(1, 10))
for b in fix_order:
    bugs = bugs - {b}
    STAGES.append((f"Stage {b}: after fixing B{b}", set(bugs)))
results = []
for name, active in STAGES:
    src = os.path.join(work, "src")
    shutil.rmtree(src, ignore_errors=True); os.makedirs(src)
    for f in ("zcx_soms_error.clas.abap", "zcl_soms_order_service.clas.abap", "zcl_soms_data_loader.clas.abap"):
        shutil.copy(os.path.join(SRC_CLASSES, f), src)
    for f in os.listdir(os.path.join(work, "tables_xml")): shutil.copy(os.path.join(work, "tables_xml", f), src)
    for f in ("zcl_soms_week4.clas.abap", "zcl_soms_week4.clas.testclasses.abap"): shutil.copy(os.path.join(HERE, "tests", f), src)
    open(os.path.join(src, "zcl_soms_pricing.clas.abap"), "w").write(make_pricing(active))
    open(os.path.join(src, "zcl_soms_billing_run.clas.abap"), "w").write(make_billing(active))
    shutil.rmtree(os.path.join(work, "output"), ignore_errors=True)
    t = subprocess.run("npx abap_transpile abap_transpile.json", shell=True, cwd=work, capture_output=True, text=True)
    if "Error" in t.stdout and "check_syntax" in t.stdout:
        print(name, "SYNTAX ERROR:", [l for l in t.stdout.split("\n") if "Error" in l][:2]); results.append((name, None, None, [])); continue
    r = subprocess.run("node output/index.mjs --keep-going", shell=True, cwd=work, capture_output=True, text=True)
    out = re.sub(r"(?<!\n)(ZCL_SOMS_[A-Z0-9]+: running)", r"\n\1", r.stdout + r.stderr)
    open(os.path.join(HERE, "logs", re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_") + ".txt"), "w").write(out)
    failed = re.findall(r"running ltcl_week4->(\w+), FAILED", out)
    m = re.search(r"(\d+) failed, (\d+) run", out)
    nrun = int(m.group(2)) if m else 11
    nfail = int(m.group(1)) if m else len(failed)
    results.append((name, nfail, nrun, failed)); print(name, "->", nfail, "failed of", nrun, failed)
json.dump(results, open(os.path.join(HERE, "logs", "stage_results.json"), "w"), indent=1)
