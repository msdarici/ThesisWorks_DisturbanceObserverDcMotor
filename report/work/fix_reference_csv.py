import csv, bisect
from pathlib import Path
p=Path("C:/git/ThesisWorks_DisturbanceObserverDcMotor/report/figures/simulation_tracking.csv")
with p.open(newline="") as f:
    reader=csv.DictReader(f); fields=reader.fieldnames; rows=list(reader)
# Preserve recorded values at known source event times (3 s stair period).
events=[(float(r["Time_s"]),r["Komut_Poz"]) for r in rows if float(r["Time_s"]) in (0,3,6,9,12)]
assert len(events)==5
for r in rows:
    k=bisect.bisect_right([e[0] for e in events],float(r["Time_s"]))-1
    r["Komut_Poz"]=events[k][1]
with p.open("w",newline="") as f:
    writer=csv.DictWriter(f,fieldnames=fields);writer.writeheader();writer.writerows(rows)
print("CSV position reference resampled with zero-order hold.")
