# 01_time_converter.py
# Convert integer minutes -> human friendly string
# Example: 130 -> "2 hrs 10 minutes"

def minutes_to_human(minutes: int) -> str:
    if minutes < 0:
        raise ValueError("minutes must be non-negative")
    hours = minutes // 60
    mins = minutes % 60
    hours_part = ""
    mins_part = ""
    if hours > 0:
        hours_part = f"{hours} hr" + ("s" if hours != 1 else "")
    # Decide whether to show minutes when zero: show "0 minutes" when hours==0, else show "0 minutes" too (keeps format)
    mins_part = f"{mins} minute" + ("s" if mins != 1 else "")
    if hours_part:
        return f"{hours_part} {mins_part}"
    else:
        return mins_part

def main():
    try:
        inp = input("Enter total minutes (integer): ").strip()
        minutes = int(inp)
        print(minutes_to_human(minutes))
    except Exception as e:
        print("Error:", e)

if __name__ == "__main__":
    main()
