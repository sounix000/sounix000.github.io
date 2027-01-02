# Reviewing a Java code snippet

Author: Souvik Sarkar  
Date: 2020-11-09  
Topic: Software  
URL: https://cuimri.com/posts/java-code-review/

> Reviewing and refactoring a Java string-frequency counter for clarity and efficiency.

## API reference

For this section, I assumed that the method in the code sample is part of a
class `NeedlesInHaystack`.


### Class: `NeedlesInHaystack`

This class provides functionality to search for multiple needle strings within
a single haystack string and outputs the frequency of each needle's
occurrence.


#### Method: `findNeedles`

-   **Type:** `public static`
-   **Parameters:**
    -   `String haystack` &#x2014; the text within which to search for the needles
    -   `String[] needles` &#x2014; an array of strings representing the words
        (needles) to be counted in the haystack
-   **Returns:** `void` (prints results to the console)
-   **Usage:** prints the number of times each string in the `needles` array
    appears in the `haystack` string


#### Example

```java
String haystack = "Google Cloud provides APIs to use Google's ML/AI capabilities.";
String[] needles = {"Google", "API", "documentation", "AWS", "ML/AI"};
NeedlesInHaystack.findNeedles(haystack, needles);
```

Output:

```
Google: 2
API: 0
documentation: 0
AWS: 0
ML/AI: 1
```


## Suggestions for code improvement

After reviewing the code sample, I have the following suggestions for
improvement:

-   **Limit the number of needles.** The current code restricts the length of the
    `needles` array to five. If this is a strict requirement, modify the message
    in the print statement within the `if` block to "Use a maximum of five
    words!". This provides clearer guidance than "Too many&#x2026;".
-   **Assign `needles.length` to a variable.** Store `needles.length` in a
    variable and use it throughout. Reading an array's length is cheap, so the
    gain is in readability rather than speed.
-   **Optimize `haystack.split()`.** Move the split statement outside of the loop
    &#x2014; the `words` array does not change with each iteration, so splitting the
    haystack only once is more efficient.
-   **Improve readability.** In the third `for` loop, use `k` as the iterator
    variable, as `i` and `j` are already in use in nearby loops.
-   **Consider a `HashMap` later.** If the method is changed to return the counts
    instead of printing them, a `HashMap<String, Integer>` from needle to count
    is the natural return type. The suggested code below keeps the array, to
    stay close to the original.


### Suggested code

Here is the revised code, incorporating the suggested improvements for
efficiency and clarity:

```java
public class NeedlesInHaystack {
    public static void findNeedles(String haystack, String[] needles) {
        // Store the length of the needles array in a variable
        int needlesLength = needles.length;

        // Keep the original limit of five needles, with a clearer message
        if (needlesLength > 5) {
            System.out.println("Use a maximum of five words!");
            return;
        }


        // Split the haystack string once
        String[] words = haystack.split("[ \"'\t\n\b\f\r]", 0);

        // Create an array to store the frequency counts
        int[] countArray = new int[needlesLength];

        // Iterate through the needles and count their occurrences
        for (int i = 0; i < needlesLength; i++) {
            for (int j = 0; j < words.length; j++) {
                if (words[j].compareTo(needles[i]) == 0) {
                    countArray[i]++;
                }
            }
        }

        // Print the results
        for (int k = 0; k < needlesLength; k++) {
            System.out.println(needles[k] + ": " + countArray[k]);
        }
    }

    public static void main(String[] args) {
        // Hard-coded values for demonstration
        // Ideally, values should be received from standard input
        String haystack = "Google Cloud provides APIs to use Google's ML/AI capabilities.";
        String[] needles = {"Google", "API", "documentation", "AWS", "ML/AI"};
        findNeedles(haystack, needles);
    }
}
```


### Sample output

```
Google: 2
API: 0
documentation: 0
AWS: 0
ML/AI: 1
```
