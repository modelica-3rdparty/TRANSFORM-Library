within TRANSFORM.Nuclear.DoseCalculations;
model Dose_GammaPointSource "Dose model for a point source of gamma rays"
  input SI.Length r "Distance from source" annotation(Dialog(group="Inputs"));
  input SItf.InverseTime C "Source activity" annotation(Dialog(group="Inputs"));
  input SI.Energy E "Photon energy released per decay" annotation(Dialog(group="Inputs"));
  input SI.MassAttenuationCoefficient mu_rho = 0.0027 "Mass energy-absorption coefficient of the dosed material" annotation(Dialog(group="Inputs"));
  parameter SItf.Dose D_start = 0 "Initial dose" annotation(Dialog(tab="Initialization"));
  SItf.Dose D(start=D_start) "Accumulated dose";
equation
  der(D) = C*E*mu_rho/(4*Modelica.Constants.pi*r^2);
  annotation (defaultComponentName="dose",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Dose at the distance <code>r</code> from a small source of gamma rays:</p>
<pre>der(D) = C*E*mu_rho/(4*pi*r^2)</pre>
<p>with the activity <code>C</code>, the photon energy per decay <code>E</code> and the mass energy-absorption coefficient <code>mu_rho</code>.</p>
<h4>Assumptions and limits</h4>
<p>Only the photons that arrive directly count: nothing between source and point absorbs or scatters them. <code>mu_rho</code> depends on the photon energy and on the material that receives the dose, so set it for each case. For several photon energies per decay, use one model for each and add the doses.</p>
</html>"));
end Dose_GammaPointSource;
