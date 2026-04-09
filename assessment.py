"""Minutes to Human Readable Format"""
def convert_minutes(minutes):
    hrs = minutes // 60
    mins = minutes % 60

    if hrs > 0 and mins > 0:
        return f"{hrs} hr{'s' if hrs > 1 else ''} {mins} minutes"
    elif hrs > 0:
        return f"{hrs} hr{'s' if hrs > 1 else ''}"
    else:
        return f"{mins} minutes"

print(convert_minutes(130))  
print(convert_minutes(110))


"""Remove Duplicates from String"""

def remove_duplicates(s):
    result = ""
    
    for ch in s:
        if ch not in result:
            result += ch
            
    return result


# Test
print(remove_duplicates("programming"))  
