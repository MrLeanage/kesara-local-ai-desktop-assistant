"""Versioned weighted capability scoring."""
WEIGHTS = {"Reasoning":15,"Autonomous execution":15,"Software engineering":15,"Computer control":10,"Self-correction":10,"Security and reliability":10,"Memory":7,"Communication":5,"Tool integration":5,"Speed":4,"Efficiency":4}
SUITE = "kesara-v1"

def overall(grades):
    for key, value in grades.items():
        if key not in WEIGHTS or isinstance(value, bool) or not isinstance(value, (int,float)) or not 0 <= value <= 100:
            raise ValueError("Invalid capability grade")
    if set(grades) != set(WEIGHTS):
        return None
    return round(sum(WEIGHTS[k]*grades[k] for k in WEIGHTS)/100, 2)
