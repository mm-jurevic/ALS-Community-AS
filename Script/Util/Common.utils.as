mixin bool isValid(const UObject Self) {
    return IsValid(Self);
}

mixin bool isNotValid(const UObject Self) {
    return !IsValid(Self);
}