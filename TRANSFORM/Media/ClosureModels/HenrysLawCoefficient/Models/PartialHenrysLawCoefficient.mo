within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
partial model PartialHenrysLawCoefficient "Base model of a Henry's law coefficient"
  parameter Integer nC = 1 "# of substances";
  input SI.Temperature T "Temperature"
    annotation (Dialog(group="Inputs"));
  output SItf.HenrysLawCoefficient kHs[nC] "Henry's law coefficient of each substance"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  annotation (defaultComponentName="henrysLawCoeff",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -102,-100},{102,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/HenrysLawCoefficient.jpg")}),
                                                     Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialHenrysLawCoefficient;
