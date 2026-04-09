def remove_duplicates(s):
    s = s.replace(" ", "")
    s2 = ''
    for i in s:
        if i not in s2:
            s2 += i
    return s2
s = input("Enter a string: ")
print(remove_duplicates(s))
