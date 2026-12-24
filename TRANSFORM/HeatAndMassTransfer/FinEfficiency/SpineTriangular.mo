within TRANSFORM.HeatAndMassTransfer.FinEfficiency;
model SpineTriangular "Conical pin fin efficiency model"
  extends TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses.PartialFinEfficiency;
  parameter Boolean use_NonDimensional = false "= true to set mL, false to compute it from the inputs";
  input SI.CoefficientOfHeatTransfer alpha "Average heat transfer coefficient" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length D "Fin diameter at the base" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length L "Fin length" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SItf.NonDim mL = sqrt(4*alpha/(lambda*D))*L "Non-dimensional fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  SI.Area surfaceArea= 0.5*Modelica.Constants.pi*D*sqrt(L^2+0.25*D^2) "Fin surface area that eta refers to";
equation
  // Near mL = 0 the formula is 0/0: first terms of its series
  eta = noEvent(if mL > 1e-3 then 2*TRANSFORM.Math.besselI(2,2*mL)/(mL*TRANSFORM.Math.besselI(1,2*mL)) else 1 - mL^2/6);
  annotation (defaultComponentName="finEfficiency",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/SpineTriangular.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end SpineTriangular;
