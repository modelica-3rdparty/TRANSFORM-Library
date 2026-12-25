within TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models;
model GenericCoefficient "Sieverts' law | User defined"
extends PartialSievertsLawCoefficient;
  input Real kS0=0 "Sieverts' law coefficient [mol/(m3.Pa^0.5)]"
    annotation (Dialog(group="Inputs"));
  input Real kSs0[nC]=fill(kS0,nC) "Sieverts' law coefficient of each substance [mol/(m3.Pa^0.5)]"
    annotation (Dialog(group="Inputs"));
equation
  kSs = kSs0;
    annotation (Dialog(group="Inputs"),
              defaultComponentName="sievertsLawCoeff",
Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Sieverts' law coefficients given by the user, in mol/(m3.Pa^0.5): <code>kS0</code> for all substances, or <code>kSs0</code> for each. Both are inputs and may change in time, for example with <code>T</code>.</p>
<p>The default is zero: the gas does not dissolve.</p>
</html>"));
end GenericCoefficient;
