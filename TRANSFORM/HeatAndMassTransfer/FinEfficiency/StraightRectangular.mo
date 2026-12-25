within TRANSFORM.HeatAndMassTransfer.FinEfficiency;
model StraightRectangular "Rectangular straight fin efficiency model"
  extends TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses.PartialFinEfficiency;
  parameter Boolean use_NonDimensional = false "= true to set mL, false to compute it from the inputs";
  input SI.CoefficientOfHeatTransfer alpha "Average heat transfer coefficient" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length th "Fin thickness" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length L "Fin length" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length W "Fin width along the wall" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SItf.NonDim mL = sqrt(2*alpha/(lambda*th))*L "Non-dimensional fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  SI.Area surfaceArea = 2*W*L "Fin surface area that eta refers to";
equation
  // Near mL = 0 the formula is 0/0: first terms of its series
  eta = noEvent(if mL > 1e-3 then Modelica.Math.tanh(mL)/mL else 1 - mL^2/3);
  annotation (defaultComponentName="finEfficiency",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/StraightRectangular.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency of a flat fin of constant thickness on a flat wall. No heat leaves at the tip and the narrow side edges, and <code>surfaceArea</code> leaves them out. To include the tip, add half the thickness to <code>L</code>.</p>
</html>"));
end StraightRectangular;
