within TRANSFORM.Controls.FeedForward;
model getRPM_centrifugalPump
  "Pump speed in rpm for a wanted flow and pressure rise"
 extends Modelica.Blocks.Interfaces.SO(y(start=1100));
 import solveLSQ = Modelica.Math.Matrices.leastSquares;
  parameter Modelica.Units.SI.VolumeFlowRate q_nom[:]={0.0,0.001,0.0015}
    "Volume flow rates of the head curve of one pump"
    annotation (Dialog(group="Nominal pump characteristic"));
  parameter Modelica.Units.SI.Height head_nom[size(q_nom, 1)]={60,30,0}
    "Head at each flow of q_nom"
    annotation (Dialog(group="Nominal pump characteristic"));
  parameter Modelica.Units.NonSI.AngularVelocity_rpm omega_RPM_nom=1500
    "Rotational speed of the head curve"
    annotation (Dialog(group="Nominal operating point"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_nom=1
    "Not used; the flow is m_flow_ref"
    annotation (Dialog(tab="Initialization"));
  parameter SI.Density d_nom=1000 "Nominal density"
    annotation (Dialog(group="Nominal operating point"));
  input Modelica.Units.SI.MassFlowRate m_flow_ref "Wanted mass flow rate of one pump"
    annotation (Dialog(group="Inputs"));
  input Modelica.Units.SI.Density d_inlet=d_nom "Density at the pump inlet"
    annotation (Dialog(group="Inputs"));
 input Real dp "Pressure rise of the pump [Pa]" annotation(Dialog(group="Inputs"));
 parameter Boolean explicitCalculation=true "= true to solve for y directly, false to leave it to the tool";
  constant Modelica.Units.SI.Acceleration g=Modelica.Constants.g_n "Gravitational acceleration";
 Real a,b,c; // a*n^2+b*b+c=0
 Real ABC[3] "Coefficients of the parabola of g*head over flow";
equation
  // Calculation of pump characteristics
   ABC=solveLSQ([{q_nom[i]^2 for i in 1:size(q_nom, 1)}, q_nom, ones(
      size(q_nom, 1), 1)], g*head_nom);
  c=m_flow_ref^2/d_inlet*ABC[1]-dp;
  b=m_flow_ref/omega_RPM_nom*ABC[2];
  a=d_inlet/omega_RPM_nom^2*ABC[3];
  if explicitCalculation then
    // Choose largest root
    y=(-b+sqrt(b^2-4*a*c))/(2*a); // general second order solution
  else
    dp = (ABC[1]*(m_flow_ref*m_flow_ref/(d_inlet*d_inlet)) + ABC[2]*(y/omega_RPM_nom)*m_flow_ref
      /d_inlet + ABC[3]*(y^2/(omega_RPM_nom*omega_RPM_nom)))*d_inlet;
  end if;
  annotation (defaultComponentName="getRPM",
          Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                          Text(
          extent={{-58,58},{56,-58}},
          textColor={0,0,0},
          textString="output
=
f(inputs)"),
        Text(
          extent={{-102,-116},{104,-128}},
          textColor={0,0,0},
          textString="%name")}),                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Rotational speed in rpm at which a centrifugal pump gives the flow <code>m_flow_ref</code> against the pressure rise <code>dp</code>, for use as a feed forward signal. The head curve is a parabola fitted to <code>q_nom</code> and <code>head_nom</code>, moved to other speeds with the similarity laws:</p>
<pre>dp/d = A*(m_flow_ref/d)^2 + B*(m_flow_ref/d)*(y/omega_RPM_nom) + C*(y/omega_RPM_nom)^2</pre>
<p>For pumps in parallel, <code>m_flow_ref</code> is the flow of one pump.</p>
</html>"));
end getRPM_centrifugalPump;
