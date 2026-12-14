within TRANSFORM.Utilities;
model printToFile "Writes a variable to a text file at fixed intervals"
  input Real x "Variable to be written" annotation(Dialog(group="Inputs"));
  parameter Real dtime "Time between two lines [s]";
  parameter String fileName = "" "File name, such as myfile.txt; empty for the message window";
equation
 if rem(time,dtime) == 0 then
    Modelica.Utilities.Streams.print(String(time) + "," + String(x), fileName);
 end if;
  annotation (defaultComponentName="print",
  Documentation(info="<html>
<p>Writes the time and <code>x</code>, separated by a comma, to a text file every <code>dtime</code>.</p>
<ul>
<li>A line is written only where an output point of the simulation is a whole multiple of <code>dtime</code>. With <code>dtime = 60</code>, a stop time of 500 s works with 500 intervals; with 490 intervals most lines are missing.</li>
<li>Choose a <code>dtime</code> such as 1 or 0.5: a multiple of 0.1 is not exact in the computer, so lines can be missing.</li>
<li>Lines are added to an existing file: delete it before a new run.</li>
</ul>
</html>"), Icon(graphics={Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-56,24},{52,-16}},
          textColor={0,0,0},
          textString="%name")}));
end printToFile;
