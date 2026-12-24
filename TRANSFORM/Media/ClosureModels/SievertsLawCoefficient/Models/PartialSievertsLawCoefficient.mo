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
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the models that give Sieverts' law coefficients. A gas of two atoms, such as hydrogen, splits when it dissolves in a metal, so its concentration there is <code>C = kSs*sqrt(p)</code>, with <code>C</code> in mol/m3 of metal and the partial pressure <code>p</code> of the gas in Pa.</p>
<p>A model built on it takes the temperature <code>T</code> and sets <code>kSs</code>, one value for each of the <code>nC</code> substances, in mol/(m3.Pa^0.5). Whether <code>C</code> counts atoms or molecules depends on the data: the two differ by a factor of 2.</p>
</html>"));
end PartialSievertsLawCoefficient;
