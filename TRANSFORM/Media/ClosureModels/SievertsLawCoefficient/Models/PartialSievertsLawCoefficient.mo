within TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models;
partial model PartialSievertsLawCoefficient "Base model of a Sieverts' law coefficient"
  parameter Integer nC = 1 "# of substances";
  input SI.Temperature T "Temperature"
    annotation (Dialog(group="Inputs"));
  output Real kSs[nC] "Sieverts' law coefficient of each substance [mol/(m3.Pa^0.5)]" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  annotation (defaultComponentName="sievertsLawCoeff",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -102,-100},{102,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/SievertsLawCoefficient.jpg")}),
                                                     Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialSievertsLawCoefficient;
