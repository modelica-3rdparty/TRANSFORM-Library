within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model ArrheniusMassDiffusionCoefficient "Diffusion coefficient from the Arrhenius equation"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialMassDiffusionCoefficient;
  input SI.Temperature T[nVs[1]] = Material.temperature(states) "Temperature" annotation(Dialog(group="Inputs"));
  input SI.MolarEnergy Ea[nVs[1],nC] "Activation energy" annotation(Dialog(group="Inputs"));
  input Real A[nVs[1],nC] "Pre-exponential factor, the limit at high temperature [m2/s]" annotation(Dialog(group="Inputs"));
  input Real beta[nVs[1],nC] = fill(1.0,nVs[1],nC) "Exponent on Ea/(R*T)" annotation(Dialog(group="Inputs"));
  input SI.MolarHeatCapacity R = Modelica.Constants.R "Universal gas constant" annotation(Dialog(group="Inputs"));
equation
  for ic in 1:nC loop
  for i in 1:nVs[1] loop
    D_abs[i,ic] = A[i,ic]* exp(-(Ea[i,ic]/ (R* T[i]))^ beta[i,ic]);
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion coefficient of each trace substance in each volume of a wall, which rises with the temperature of the volume.</p>
<h4>Equations</h4>
<p>For volume <code>i</code> and substance <code>ic</code>, in m2/s:</p>
<pre>
D_abs[i, ic] = A[i, ic]*exp(-(Ea[i, ic]/(R*T[i]))^beta[i, ic])
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The exponent <code>beta</code> acts on the whole ratio <code>Ea/(R*T)</code>, not on the temperature alone.</li>
<li>It can not be chosen as <code>DiffusionCoeff</code> of <code>HMTransfer_1D</code>, which takes the models of <code>TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient</code>: use <code>ArrheniusEquation</code> there.</li>
</ul>
</html>"));
end ArrheniusMassDiffusionCoefficient;
