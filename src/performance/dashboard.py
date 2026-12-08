"""Read-only desktop dashboard for recorded benchmark results."""
import tkinter as tk
from tkinter import ttk
from .scoring import WEIGHTS
from .database import History

def dashboard(parent, path):
    win = tk.Toplevel(parent)
    win.title("Kesara — Performance")
    win.geometry("920x670")
    win.minsize(650, 450)
    history = History(path)
    title = ttk.Label(win, text="Kesara performance | /100", font=("Segoe UI", 18, "bold"))
    title.pack(anchor="w", padx=16, pady=12)
    summary = ttk.Label(win, text="")
    summary.pack(anchor="w", padx=16, pady=4)
    grades = ttk.Treeview(win, columns=("weight","actual","predicted"), show="tree headings", height=11)
    grades.heading("#0",text="Capability")
    for key,label in (("weight","Weight %"),("actual","Measured /100"),("predicted","Predicted /100")):
        grades.heading(key,text=label)
        grades.column(key,width=115,anchor="center")
    grades.pack(fill="x",padx=16,pady=8)
    ttk.Label(win,text="Change and benchmark history").pack(anchor="w",padx=16)
    frame=ttk.Frame(win)
    frame.pack(fill="both",expand=True,padx=16,pady=8)
    log=ttk.Treeview(frame,columns=("time","type","model","grade"),show="headings")
    for k,label,w in (("time","Recorded UTC",175),("type","Type",100),("model","Candidate",260),("grade","Overall",80)):
        log.heading(k,text=label)
        log.column(k,width=w)
    scroll=ttk.Scrollbar(frame,orient="vertical",command=log.yview)
    log.configure(yscrollcommand=scroll.set)
    scroll.pack(side="right",fill="y")
    log.pack(fill="both",expand=True)
    def display(value):
        return "Not measured" if value is None else str(value)
    def refresh():
        rows=history.records()
        actual=next((r for r in rows if r["kind"] in ("baseline","measurement")),None)
        predicted=next((r for r in rows if r["kind"]=="prediction"),None)
        summary.configure(text="Measured: "+display(actual["score"] if actual else None)+"   |   Predicted: "+display(predicted["score"] if predicted else None)+"   |   "+(actual["candidate"] if actual else "No benchmark runs"))
        for tree in (grades,log):
            tree.delete(*tree.get_children())
        for name,weight in WEIGHTS.items():
            grades.insert("","end",text=name,values=(weight,display(actual["grades"].get(name) if actual else None),display(predicted["grades"].get(name) if predicted else None)))
        for r in rows:
            log.insert("","end",values=(r["created"][:19],r["kind"],r["candidate"],display(r["score"])))
    ttk.Button(win,text="Refresh",command=refresh).pack(anchor="e",padx=16,pady=8)
    refresh()
    return win
