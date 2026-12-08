within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Functions;
// smoothOrder and derivative are repeated on purpose: OpenModelica 1.27 does not take them
// from the aliased function and then cannot build a model that differentiates this call.
function PerformanceCurve = TRANSFORM.Math.PerformanceCurve
  "Deprecated: identical to TRANSFORM.Math.PerformanceCurve"
  annotation (
    smoothOrder=1,
    derivative(
      zeroDerivative=x_curve,
      zeroDerivative=y_curve,
      zeroDerivative=d,
      zeroDerivative=delta) = TRANSFORM.Math.PerformanceCurve_der,
    obsolete="Deprecated in 1.4.0 and removed in 1.5.0: identical to TRANSFORM.Math.PerformanceCurve; use TRANSFORM.Math.PerformanceCurve");
