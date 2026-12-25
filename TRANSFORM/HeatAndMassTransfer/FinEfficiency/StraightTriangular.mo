within TRANSFORM.HeatAndMassTransfer.FinEfficiency;
model StraightTriangular "Triangular straight fin efficiency model"
  extends TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses.PartialFinEfficiency;
  parameter Boolean use_NonDimensional = false "= true to set mL, false to compute it from the inputs";
  input SI.CoefficientOfHeatTransfer alpha "Average heat transfer coefficient" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length th "Fin thickness at the base" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length L "Fin length" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length W "Fin width along the wall" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SItf.NonDim mL = sqrt(2*alpha/(lambda*th))*L "Non-dimensional fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  SI.Area surfaceArea = 2*W*sqrt(L^2 + (0.5*th)^2) "Fin surface area that eta refers to";
equation
  // Near mL = 0 the formula is 0/0: first terms of its series
  eta = noEvent(if mL > 1e-3 then TRANSFORM.Math.besselI(1,2*mL)/(mL*TRANSFORM.Math.besselI(0,2*mL)) else 1 - mL^2/2);
  annotation (defaultComponentName="finEfficiency",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/StraightTriangular.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency of a straight fin on a flat wall that narrows evenly to a sharp edge. <code>StraightRectangular</code> is the fin of constant thickness.</p>
<h4>Equations</h4>
<pre>eta = I1(2*mL)/(mL*I0(2*mL))
mL = sqrt(2*alpha/(lambda*th))*L
surfaceArea = 2*W*sqrt(L^2 + (th/2)^2)</pre>
<p><code>I0</code> and <code>I1</code> are modified Bessel functions of the first kind.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The temperature is uniform over each cross section, which holds for a thin fin with <code>alpha*th/lambda</code> much smaller than 1.</li>
<li>The narrow side edges are not in <code>surfaceArea</code>.</li>
</ul>
</html>"));
end StraightTriangular;
