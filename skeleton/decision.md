# 1. Record decisions

Status: accepted

## Context

Some choices are expensive to reverse, and the reasons behind them are lost unless written down.

## Decision

Every such choice gets a file in this directory, numbered in order, with a status line and the sections Context, Decision and Consequences. The text of a file is never edited after it is merged. A reversal is a new file, and the status line of the old one then names it.

## Consequences

The history of the design can be read in order. Writing a decision down costs a few minutes at the moment it is made.
