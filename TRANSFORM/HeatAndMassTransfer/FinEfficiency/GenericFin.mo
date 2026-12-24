within TRANSFORM.HeatAndMassTransfer.FinEfficiency;
model GenericFin "Constant cross-section fin efficiency model"
  import Modelica.Math.tanh;
  extends TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses.PartialFinEfficiency;
  parameter Boolean use_NonDimensional = false "= true to set mL, false to compute it from the inputs";
  parameter Boolean use_adiabaticTip = true "= true for an adiabatic tip, false for a convective tip";
  input SI.CoefficientOfHeatTransfer alpha "Average heat transfer coefficient" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length perimeter "Perimeter of the fin cross-section" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length L "Fin length" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Area crossArea "Fin cross-sectional area" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SItf.NonDim mL = sqrt(perimeter*alpha/(lambda*crossArea))*L "Non-dimensional fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  SI.Area surfaceArea = if use_adiabaticTip then perimeter*L else perimeter*L + crossArea "Fin surface area that eta refers to";
  SItf.NonDim AR_tip = crossArea/(perimeter*L) "Tip area ratio";
protected
  Real eta_sides(unit="1") "Efficiency with an adiabatic tip";
equation
  // Near mL = 0 the formula is 0/0: first terms of its series
  eta_sides = noEvent(if mL > 1e-3 then tanh(mL)/mL else 1 - mL^2/3);
  if use_adiabaticTip then
    eta = eta_sides;
  else
    eta = (eta_sides + AR_tip)/((1 + mL^2*AR_tip*eta_sides)*(1 + AR_tip));
  end if;
  annotation (defaultComponentName="finEfficiency",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(
          extent={{-100,-100},{100,100}},
          fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/GenericAdiabaticFin.jpg",
          visible=DynamicSelect(true, use_adiabaticTip)),
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/GenericConvectiveFin.jpg",visible=DynamicSelect(false, not use_adiabaticTip))}),
        Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency of a straight fin whose cross-section has any shape and does not change along its length.</p>
<h4>Use</h4>
<ul>
<li>With <code>use_adiabaticTip = false</code>, the tip gives off heat with the same coefficient as the sides, and its area is part of <code>surfaceArea</code>. Do not add it again.</li>
</ul>
</html>"));
end GenericFin;
