## BTWeightedSelector

For use with Godot 4.6 and LimboAI 1.8.0. Adds the BTWeightedSelector composite.

The BTWeightedSelector is intended to be used like the BTProbabilitySelector, but takes its weightings from a member of the `agent`.
For example, if you have a `stats` Resource, you can use `agent.stats.style` as the weight for a Style branch, `agent.stats.damage` for a Damage branch, and `agent.stats.aggression` for an aggression branch.

Free to use, modify, or redistribute. Provided without warranty, explicit or implied: use at your own risk.
