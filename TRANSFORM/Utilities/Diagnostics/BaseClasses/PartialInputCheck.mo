within TRANSFORM.Utilities.Diagnostics.BaseClasses;
block PartialInputCheck "Base block of a check of two signals"
  extends Modelica.Blocks.Icons.Block;
  parameter Modelica.Units.SI.Time startTime=0
    "Time from the start of the run until the check begins";
  parameter Real threshold(min=0) = 1E-2
    "Threshold for the difference of the inputs";
  parameter String message = "Inputs differ by more than threShold" "Text shown when the check fails";
  Modelica.Blocks.Interfaces.RealInput u1 "First value to check"
       annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput u2 "Second value to check"
       annotation (Placement(transformation(extent={{-140,-80},{-100,-40}})));
protected
  parameter Modelica.Units.SI.Time t0(fixed=false)
    "Time at which the check begins";
initial equation
  t0 = time + startTime;
  annotation (Icon(graphics={Text(
          extent={{-62,-54},{54,-84}},
          textColor={162,29,33},
          textString="%threshold")}),
Documentation(info="<html>
<p>
Partial model that can be used to check whether its
inputs satisfy a certain condition such as equality within
a prescribed threshold.
</p>
</html>"));
end PartialInputCheck;
