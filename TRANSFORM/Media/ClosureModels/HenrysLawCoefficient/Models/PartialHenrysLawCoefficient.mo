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
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the models that give Henry's law coefficients. A gas dissolves in a liquid until its concentration there is <code>C = kHs*p</code>, with <code>C</code> in mol/m3 of liquid and the partial pressure <code>p</code> of the gas in Pa. A large coefficient therefore means a soluble gas; other definitions use the inverse.</p>
<p>A model built on it takes the temperature <code>T</code> and sets <code>kHs</code>, one value for each of the <code>nC</code> substances, in mol/(m3.Pa).</p>
</html>"));
end PartialHenrysLawCoefficient;
