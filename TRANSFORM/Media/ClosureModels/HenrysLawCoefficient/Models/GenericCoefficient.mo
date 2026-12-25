within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
model GenericCoefficient "Henry's law | User defined"
extends PartialHenrysLawCoefficient;
  input SItf.HenrysLawCoefficient kH0=0 "Henry's law coefficient"
    annotation (Dialog(group="Inputs"));
  input SItf.HenrysLawCoefficient kHs0[nC]=fill(kH0, nC)
    "Henry's law coefficient of each substance" annotation (Dialog(group="Inputs"));
equation
  kHs = kHs0;
  annotation (defaultComponentName="henrysLawCoeff",
Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Henry's law coefficients given by the user, in mol/(m3.Pa): <code>kH0</code> for all substances, or <code>kHs0</code> for each. Both are inputs and may change in time, for example with <code>T</code>.</p>
<p>The default is zero: the gas does not dissolve.</p>
</html>"));
end GenericCoefficient;
