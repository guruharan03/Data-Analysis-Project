def convert_minutes(total_minutes):
    hours = total_minutes // 60
    minutes = total_minutes % 60

    if hours == 1:
        h_label = "hr"
    else:
        h_label = "hrs"

    if minutes == 1:
        m_label = "minute"
    else:
        m_label = "minutes"

    result = str(hours) + " " + h_label + " " + str(minutes) + " " + m_label
    return result

minutes = int(input("Enter the total minutes: "))
print(convert_minutes(minutes))