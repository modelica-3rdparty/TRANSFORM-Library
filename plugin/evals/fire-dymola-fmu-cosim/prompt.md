---
max_turns: 4
allowed_tools: [Read, Glob, Grep, Skill]
tags: [firing]
---

I exported my Modelica pump loop from Dymola as a co-simulation unit and drive it from Python with fmpy. It runs fine with constant inputs, but when I change the valve opening halfway through the run it dies inside the step call. What is going on?
