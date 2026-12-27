"""
Generates the SOMS billing classes with deliberately injected bugs (Week 4 simulation).
make_pricing(bugs) and make_billing(bugs) take the correct Week 3 source and re-introduce
the bugs B1 ... B9 that are listed in the Week 4 report. An empty set returns the corrected code.
"""
import re, os
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "classes")

def _rep(text, old, new):
    assert old in text, "pattern not found: " + old[:60]
    return text.replace(old, new, 1)

def make_pricing(bugs):
    t = open(os.path.join(SRC, "zcl_soms_pricing.clas.abap")).read()
    if 1 in bugs:   # B1 wrong comparison operator at the upper tier limit
        t = _rep(t, "IF gross_amount >= c_tier2_limit.", "IF gross_amount > c_tier2_limit.")
    if 2 in bugs:   # B2 tax calculated on the gross amount instead of the discounted amount
        t = _rep(t, "result-tax_amount      = result-taxable_amount * c_tax_pct / 100.",
                    "result-tax_amount      = gross_amount * c_tax_pct / 100.")
    if 3 in bugs:   # B3 amount type without decimals
        t = _rep(t, "TYPES ty_amount  TYPE p LENGTH 15 DECIMALS 2.", "TYPES ty_amount  TYPE p LENGTH 15 DECIMALS 0.")
    return t

def make_billing(bugs):
    t = open(os.path.join(SRC, "zcl_soms_billing_run.clas.abap")).read()
    # B4 / B5: selection of the due orders
    where_ok = "      WHERE status        = @c_status_new\n        AND delivery_date <= @run_date\n"
    if 4 in bugs and 5 in bugs:
        t = _rep(t, where_ok, "      WHERE delivery_date < @run_date\n")
    elif 4 in bugs:
        t = _rep(t, where_ok, "      WHERE status        = @c_status_new\n        AND delivery_date < @run_date\n")
    elif 5 in bugs:
        t = _rep(t, where_ok, "      WHERE delivery_date <= @run_date\n")
    # B6 claim UPDATE without the status condition
    if 6 in bugs:
        t = _rep(t, "      WHERE order_id = @order-order_id\n        AND status   = @c_status_new.",
                    "      WHERE order_id = @order-order_id.")
    # B7 TRY around the whole loop instead of inside the loop
    if 7 in bugs:
        old = t[t.index("    LOOP AT lt_orders INTO DATA(ls_order).\n      TRY."): t.index("    ENDLOOP.\n  ENDMETHOD.") + len("    ENDLOOP.\n")]
        new = ("    TRY.\n"
               "        LOOP AT lt_orders INTO DATA(ls_order).\n"
               "          DATA(lv_invoice) = bill_order( order    = CORRESPONDING #( ls_order )\n"
               "                                         run_date = run_date ).\n"
               "          APPEND VALUE #( order_id   = ls_order-order_id\n"
               "                          invoice_id = lv_invoice\n"
               "                          success    = abap_true\n"
               "                          message    = 'Billed successfully' ) TO log.\n"
               "        ENDLOOP.\n"
               "      CATCH zcx_soms_error INTO DATA(lx_error).\n"
               "        APPEND VALUE #( success = abap_false\n"
               "                        message = lx_error->error_text ) TO log.\n"
               "    ENDTRY.\n")
        t = t.replace(old, new, 1)
    # B8 invoice number is not counted up
    if 8 in bugs:
        t = _rep(t, "    mv_next_invoice = mv_next_invoice + 1.\n", "")
    # B9 needless database read for every order inside the loop (N+1 pattern)
    if 9 in bugs:
        t = _rep(t, "    LOOP AT lt_orders INTO DATA(ls_order).\n",
                    "    LOOP AT lt_orders INTO DATA(ls_order).\n"
                    "      SELECT SINGLE total_amount FROM zsoms_so_hdr\n"
                    "        WHERE order_id = @ls_order-order_id\n"
                    "        INTO @ls_order-total_amount.\n")
    return t

if __name__ == "__main__":
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "buggy")
    all_bugs = set(range(1, 10))
    open(os.path.join(out, "zcl_soms_pricing.clas.abap"), "w").write(make_pricing({1, 2, 3}))
    open(os.path.join(out, "zcl_soms_billing_run.clas.abap"), "w").write(make_billing({4, 5, 6, 7, 8, 9}))
    print("written to", out)
