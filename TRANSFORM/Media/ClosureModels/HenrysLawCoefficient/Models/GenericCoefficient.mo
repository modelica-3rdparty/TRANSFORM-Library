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
        coordinateSystem(preserveAspectRatio=false)));
end GenericCoefficient;
