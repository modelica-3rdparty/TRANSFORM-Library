within TRANSFORM.Utilities.CharacteristicNumbers.Models;
model DiffusiveMassTimeConstant "Time constant of mass diffusion over a distance, as a model"
  input SI.Length L "Distance to penetrate" annotation(Dialog(group="Inputs"));
  input SI.DiffusionCoefficient D_ab "Diffusion coefficient" annotation(Dialog(group="Inputs"));
  SI.Time tau "Diffusive mass transfer time constant";
  Modelica.Blocks.Interfaces.RealOutput y "Time constant as an output signal" annotation (Placement(
        transformation(extent={{100,-10},{120,10}})));
algorithm
  tau := 0.25*L^2/D_ab;
  y:=tau;
  annotation (defaultComponentName="tau_diff",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-80,92},{200,52}},
          textString="%name",
          textColor={0,0,255}),
        Rectangle(
          extent={{20,40},{100,-40}},
          lineColor={0,0,0},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{20,26},{100,-24}},
          textColor={0,0,0},
          textString="tau")}),                       Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Approximate time for a change in concentration to penetrate the distance <code>L</code> by diffusion, <code>tau = L^2/(4*D_ab)</code>.</p>
</html>"));
end DiffusiveMassTimeConstant;
