mixin float GetAnimCurveValue(ACharacter Self, FName CurveName) {
    if (Self.Mesh.GetAnimInstance().isValid()) {
        return Self.Mesh.GetAnimInstance().GetCurveValue(CurveName);
    }

    return 0;
}

mixin bool PlayMontage(ACharacter Self, UAnimMontage Montage, float PlayRate = 1) {
    if (Self.Mesh.GetAnimInstance().isValid()) {
        Self.Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);
        return true;
    }

    return false;
}
