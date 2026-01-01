mixin float GetAnimCurveValue(ACharacter Self, FName CurveName) {
    if (Self.Mesh.GetAnimInstance().isValid()) {
        return Self.Mesh.GetAnimInstance().GetCurveValue(CurveName);
    }

    return 0;
}
