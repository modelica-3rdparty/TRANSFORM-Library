within TRANSFORM.Utilities;
model printToFile "Writes a variable to a text file at fixed intervals"
  input Real x "Variable to be written" annotation(Dialog(group="Inputs"));
  parameter Real dtime "Time between two lines [s]";
  parameter String fileName = "" "File name, such as myfile.txt; empty for the message window";
equation
  when sample(0, dtime) then
    Modelica.Utilities.Streams.print(String(time) + "," + String(x), fileName);
  end when;
  annotation (defaultComponentName="print",
  Documentation(info="<html>
<p>Writes the time and <code>x</code>, separated by a comma, to a text file every <code>dtime</code>, from time zero.</p>
<h4>Use</h4>
<ul>
<li>The lines do not depend on the output interval of the simulation. The solver stops at each of them, so results of the model change slightly, within its tolerance.</li>
<li>If the run ends at a multiple of <code>dtime</code>, OpenModelica can leave out the last line or write one after the end.</li>
<li>Lines are added to an existing file: delete it before a new run.</li>
<li>Time and <code>x</code> are written with six significant digits.</li>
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
