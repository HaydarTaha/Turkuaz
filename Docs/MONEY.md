# Decisions about money

Why `TurkishMoney` works the way it does. Decided for 0.5.0, on 27 December 2026.

| Question | Decision | Why |
| --- | --- | --- |
| What holds the amount? | `Int64`, in kuruş | It's exact, small and fast. `Double` can't hold `0,10`. `Decimal` can hold parts of a kuruş, so every amount would need a check. |
| What is the largest amount? | 92.233.720.368.547.758,07 lira, and one kuruş more below zero | The range of `Int64`. |
| What happens past that? | The result is `nil` | Amounts can come from a server, and a crash there would be worse. |
| Are there `+`, `-`, `*` and `/`? | No, there are `adding`, `subtracting`, `multiplied` and `divided` | People expect operators to give a plain value. These can't always do that without crashing. |
| When is something rounded? | Only in `multiplied(by:rounding:)` and `divided(by:rounding:)`, and the caller has to choose how | Laws and contracts ask for different ways. |
| How exact is that? | The whole product or quotient is calculated, and rounded once | `Decimal` cuts both off after about 38 digits. Until 0.8.0, multiplying did that first, and could change the result by one kuruş. |
| Why is there a division, if you can multiply? | `divided(by:rounding:)`, since 0.9.0 | Multiplying by `1 / 1.2` isn't the same as dividing by 1.2, because `Decimal` can't hold that number exactly. |
| Is there a function that splits an amount? | No, [the guide](../Sources/Turkuaz/Turkuaz.docc/Money.md#split-an-amount) shows how | Who gets the kuruş that is left over depends on your rules. |
| What about more than two decimals in text? | An error, also for `1,500` | It's more likely an English number than half a kuruş. |
| How is it written? | `₺1.250,50`, with the minus sign first | The central bank asks for the sign on the left without a space. The language institute gives the dot and the comma. |
| Does the device's language matter? | No | The text is built in the package, so it's the same on Apple platforms and Linux. |
| What is stored? | The whole number of kuruş | Like the other types, it's the `rawValue`. |
| Is there a new error? | No | `invalidFormat`, `invalidCharacters` and `invalidLength` fit. A new case in `ValidationError` would break a `switch` over every case. |

[Data sources](DATA_SOURCES.md) has the links.
