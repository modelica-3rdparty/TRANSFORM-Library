within TRANSFORM.Utilities.Visualizers.BaseClasses;
partial model Scaling "Base model that scales a value to the range 0 to 1"
  parameter Real min=0 "Value shown as 0";
  parameter Real max=1 "Value shown as 1";
  Real unScaled(min=0, max=1) "Value on the scale from 0 to 1";
  Real scaled=unScaled*(max - min) + min "Value to show";
end Scaling;
