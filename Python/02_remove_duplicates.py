# 02_remove_duplicates.py
# Remove duplicate characters from a string using a loop, preserving first occurrence order

def remove_duplicates_loop(s: str) -> str:
    result_chars = []
    seen = set()
    for ch in s:
        if ch not in seen:
            seen.add(ch)
            result_chars.append(ch)
    return ''.join(result_chars)

def main():
    s = input("Enter string: ")
    unique = remove_duplicates_loop(s)
    print("Unique string:", unique)

if __name__ == "__main__":
    main()
