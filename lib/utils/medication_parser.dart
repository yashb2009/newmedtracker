class MedicationParser {
  static final List<String> keywords = [
    "take",
    "dissolve",
    "apply",
    "insert",
    "inhale",
    "spray",
    "place",
    "pill",
    "pills",
    "puff",
    "puffs"
    "sprays",
    "inhaler",
    "drop",
    "drops",
    "syrup",
    "ointment",
    "tablet",
    "tablets",
    "by",
    "mouth",
    "for",
    "day",
    "days",
    "every",
    "morning",
    "evening",
    "night",
    "and",
    "two",
    "one",
    "three",
    "times",
    "time",
    "daily",
    "in",
    "the",
    "with",
    "capsule",
    "capsules",
    "before",
    "after",
    "breakfast",
    "lunch",
    "dinner",
    "as",
    "needed",
    "hours",
    "hour",
    "on",
    "an",
    "top",
    "of",
    "each",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "11",
    "12",
    "13",
    "14",
    "21",
    "28",
    "30",
    "60",
    "90",
    "120",
    "25",
    "50",
    "75",
    "100",
    "24",
    "1/2"
  ];

  static final List<String> startWords = ["take", "dissolve", "apply", "insert", "inhale", "spray", "place"];

  static String fuzzyMatch(List<String> list) {
    if (list.isEmpty) return "";

    List<String> outputs = [];
    List<List<String>> keys = [];

    for (int i = 0; i < list.length; i++) {
      List<String> temp = list[i].toLowerCase().split(" ");

      for (int j = 0; j < temp.length; j++) {
        if (!keywords.contains(temp[j])) {
          temp.removeAt(j);
          j--;
        }
      }

      keys.add(temp);
    }

    outputs = keys[0];

    for (int i = 1; i < keys.length; i++) {
      for (int j = 0; j < keys[i].length; j++) {
        if (outputs.contains(keys[i][j])) {
          //Skip
        } else {
          String s = "";

          for (int m = 0; m < outputs.length; m++) {
            s = '$s${outputs[m]}';
          }

          if (s.contains(keys[i][j])) {
            //Skip
          } else {
            outputs.add(keys[i][j]);
          }
        }
      }
    }

    String output = "";
    for (int m = 0; m < outputs.length; m++) {
      output = '$output${outputs[m]} ';
    }

    output = output.trim();
    return output;
  }

  static int same(String s1, String s2) {
    int count = 0;
    int length = s1.length;

    if (s1.length > s2.length) {
      length = s2.length;
    }

    for (int i = 0; i < length; i++) {
      if (s1[i] == s2[i]) {
        count++;
      }
    }
    return count;
  }

  static String extractFrequency(String description) {
    String s1 = description.toLowerCase();
    List<String> label = s1.split("\n");
    List<String> freq1 = [];
    List<String> freq2 = [];
    String line;

    for (int i = 0; i < label.length; i++) {
      line = label[i];
      for (int j = 0; j < startWords.length; j++) {
        if (same(line, startWords[j]) >= startWords[j].length - 1) {
          freq1.add(line);
          if (i + 1 < label.length && keywords.contains(label[i + 1].split(" ")[0])) {
            freq2.add(label[i + 1]);
          }
          if (i + 2 < label.length) {
            label = label.sublist(i + 2);
          } else {
            label = [];
          }
          break;
        }
      }
    }

    for (int i = 0; i < freq1.length; i++) {
      String s = freq1[i];
      String temp;
      String line1 = "";
      int max = 0;
      int index = 0;

      for (int k = 0; k < s.length; k++) {
        temp = s.substring(k);

        for (int j = 0; j < label.length; j++) {
          if (same(temp, label[j]) > max) {
            max = same(temp, label[j]);
            line1 = label[j];
            index = j;
          }
        }
      }

      if (max > 5) {
        freq1.add(line1);
        if (index + 2 < label.length) {
          label = label.sublist(index + 2);
        } else {
          label = [];
        }
      }
    }

    String result = fuzzyMatch(freq1);
    if (freq2.isNotEmpty) {
      result = '$result ${freq2[0]}';
    }
    
    if (result.isNotEmpty) {
      result = result.substring(0, 1).toUpperCase() + result.substring(1);
    }
    
    return result;
  }
}
