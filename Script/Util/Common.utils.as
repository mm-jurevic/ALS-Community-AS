mixin bool isValid(const UObject self) {
    return IsValid(self);
}

mixin bool isNotValid(const UObject self) {
    return !IsValid(self);
}