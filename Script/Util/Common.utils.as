const FLinearColor InfoColor = FLinearColor(0.4078, 0.5922, 0.7333);
const FLinearColor WarnColor = FLinearColor(0.7333, 0.7098, 0.1608);

mixin bool IsValid(const UObject Self) {
    return IsValid(Self);
}

mixin bool IsNotValid(const UObject Self) {
    return !IsValid(Self);
}

mixin void PrintWarning(const UActorComponent Self, const FString Message) {
    Print(f"[{Self.GetOuter().Name} :: {Self.Name}] {Message}", 10, WarnColor);
}

mixin void PrintWarning(const AActor Self, const FString Message) {
    Print(f"[{Self.Name}] {Message}", 10, WarnColor);
}

mixin void PrintInfo(const UActorComponent Self, const FString Message) {
    Print(f"[{Self.GetOuter().Name} :: {Self.Name}] {Message}", 10, InfoColor);
}

mixin void PrintInfo(const AActor Self, const FString Message) {
    Print(f"[{Self.Name}] {Message}", 10, InfoColor);
}