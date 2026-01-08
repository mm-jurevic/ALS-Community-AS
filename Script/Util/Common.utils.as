const FLinearColor InfoColor = FLinearColor(0.4078, 0.5922, 0.7333);
const FLinearColor WarnColor = FLinearColor(0.7333, 0.7098, 0.1608);

mixin bool isValid(const UObject Self) {
    return IsValid(Self);
}

mixin bool isNotValid(const UObject Self) {
    return !IsValid(Self);
}

mixin void printWarning(const UActorComponent Self, const FString Message) {
    Print(f"[{Self.GetOuter().Name} :: {Self.Name}] {Message}", 10, WarnColor);
}

mixin void printWarning(const AActor Self, const FString Message) {
    Print(f"[{Self.Name}] {Message}", 10, WarnColor);
}

mixin void printInfo(const UActorComponent Self, const FString Message) {
    Print(f"[{Self.GetOuter().Name} :: {Self.Name}] {Message}", 10, InfoColor);
}

mixin void printInfo(const AActor Self, const FString Message) {
    Print(f"[{Self.Name}] {Message}", 10, InfoColor);
}