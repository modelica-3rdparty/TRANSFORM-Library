within TRANSFORM.Nuclear.DoseCalculations;
model Dose_AlphaBetaTissue
  "Dose model for alpha and low-energy beta emitters in tissue"
  input SItf.SpecificActivity A "Average emitter activity per mass of tissue" annotation(Dialog(group="Inputs"));
  input SI.Energy E_bar "Average particle energy per decay" annotation(Dialog(group="Inputs"));
  parameter SItf.Dose D_start = 0 "Initial dose" annotation(Dialog(tab="Initialization"));
  SItf.Dose D(start=D_start) "Accumulated dose";
equation
  der(D) = A*E_bar;
  annotation (defaultComponentName="dose",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Dose in tissue from an emitter of alpha or beta particles that is spread evenly in it:</p>
<pre>der(D) = A*E_bar</pre>
<p>with the activity per mass <code>A</code> and the mean energy per decay <code>E_bar</code>.</p>
<h4>Assumptions and limits</h4>
<p>All energy of the particles is absorbed in the tissue that contains the emitter, so do not use it for gamma rays or for beta particles that leave the tissue. <code>D</code> is the dose accumulated over time; the dose rate is <code>der(D)</code>.</p>
</html>"));
end Dose_AlphaBetaTissue;
