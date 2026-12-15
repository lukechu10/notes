#import "utils/template.typ": *
#import "utils/complexity-classes.typ" as class

#show: template

#set document(
  title: "Notes on Complexity Theory",
  author: "Luke Chu",
)

// Document start

#title()
_Luke Chu #h(3em) Last updated: #datetime.today().display()_

These notes cover the basics of complexity theory, building up to the theory of average-case complexity, and in particular, to the theory of quantum average-case complexity.
The sections on basic complexity classes, the polynomial hierarchy, and boolean circuits are based on the book _Computational Complexity: A Modern Approach_ by Sanjeev Arora and Boaz Barak @Arora_Barak_2009.
The section on average case complexity is primarily based on _Average-Case Complexity_ by Andrej Bogdanov and Luca Trevisan @Bogdanov_Trevisan_2021.

#outline()

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #it
]

= Basic Complexity Classes

== Turing Machines

=== Modelling Computation

The Turing Machine is a useful model of computation that allows us to formally define complexity classes. In particular, any other physically realisable model of computation can be simulated by a Turing Machine with little loss of efficiency (ignoring the possibility of quantum computation, which we will address later in these notes).

We now formally define a Turing Machine.

#definition[Turing Machine][
  A Turing Machine is described by a tuple $(Gamma, Q, delta)$ containing:
  - A finite set $Gamma$ of symbols, called the _tape alphabet_. We assume for simplicity that $Gamma$ contains a special blank symbol $square$, a special start symbol $triangle.r$, and the numbers 0 and 1.
  - A finite set $Q$ of states in which the TM's finite control can be in. We assume that $Q$ contains a special start state $q_"start"$ and a special halting state $q_"halt"$.
  - A transition function $delta: Q times Gamma^k -> Q times Gamma^(k-1) times {L, S, R}^k$, where $k >= 2$ (see @rmk:single-tape-TM).

  The Turing Machine operates as follows. It has $k$ tapes, each of which is infinite towards the right. The first tape is the input tape, which contains the input string $x$ on its leftmost cells and is blank elsewhere. The other tapes are work tapes, which are all initially blank. The TM's finite control is initially in the start state $q_"start"$ and the tape heads are all positioned at the leftmost cell of their respective tapes. At each step, the TM reads the symbols under the tape heads, applies the transition function $delta$ to determine the next state, what symbols to write on each tape, and how to move each tape head (left, stay, right). The TM continues to operate until it reaches the halting state $q_"halt"$, at which point it stops. If the TM tries to go left from the leftmost cell of a tape, it remains in the same position.
]<def:TM>

#remark[
  This is the definition of a multi-tape Turing Machine, where the first tape is the input tape and the other tapes are work tapes. It is also possible to define a single-tape Turing Machine but it is known that multi-tape Turing Machines are equivalent to single-tape Turing Machines up to quadratic slowdown.
]<rmk:single-tape-TM>

#definition[Computing a function and running time][
  Let $f: {0, 1}^* -> {0, 1}^*$ and let $T: NN -> NN$ be some functions, and let $M$ be a TM. We say that $M$ _computes_ $f$ is for every input $x in {0, 1}^*$, $M$ halts with $f(x)$ written on its output tape #footnote[We can adopt the convention that the output tape is the first work tape, and that the input tape is read-only.]. If the number of steps that $M$ takes to halt on input $x$ is at most $T(|x|)$ for every input $x$, we say that $M$ _runs in time_ $T(n)$.
]<def:TM-running-time>

=== Universality

Clearly we can represent TMs by binary strings. We can do this by encoding each element of the TM $(Gamma, Q, delta)$ as a binary string, and then using a binary encoding of a tuple to encode the entire TM. Furthermore, for simplicity, we would like the property that every binary string $x in {0, 1}^*$ represents a valid TM. We can easily achieve this by assigning all invalid binary strings to a trivial TM that immediately halts without doing anything.

With this, we can define a _Universal Turing Machine_ $U$ that takes as input $(M, x)$, where $M$ is understood to be the binary encoding of a TM #footnote[We are using an abuse of notation here by using $M$ to mean both the TM and the binary string representing the TM] and $x$ is an input string. The universal TM then simulates $M$ on input $x$, and halts with the same output as $M$ would have on input $x$.

The existence of an _efficient_ universal Turing Machine is a fundamental result. In particular, we have the following theorem.

#theorem[Efficient Universal Turing Machine][
  There exists a universal Turing Machine $U$ such that for every TM $M$ and input $x$, if $M$ runs in time $T(|x|)$, then $U$ runs in time $c T(|x|)^2$ for some constant $c$ that depends on $M$ but not on $x$.
]<thm:universal-TM>

#proof[Proof sketch][
  The idea is to have $U$ simulate $M$ step by step. We first start by converting $M$ into a single-tape TM $tilde(M)$ (see @rmk:single-tape-TM). This can incur a quadratic slowdown. We can also convert $M$ into a machine with the alphabet ${square, triangle.r, 0, 1}$. From now on, we can assume that $M$ is a single-tape TM with the alphabet ${square, triangle.r, 0, 1}$.

  We then construct the universal TM $U$ as follows. $U$ first decodes its input $(M, x)$ onto the following tapes:
  - The first tape contains the input $x$. This will represent the work tape of $M$ (remember, we are assuming that $M$ is a single-tape TM).
  - The second tape contains the transition function $delta$ of $M$.
  - The third tape contains the current state of $M$. This is initially set to the start state $q_"start"$.

  To simulate one computational step of $M$, $U$ first reads the current state of $M$ from the third tape, and then reads the symbol under the first tape head (which is the work tape of $M$). It then scans through the second tape to find the corresponding transition in $delta$. This takes time proportional to the size of $delta$, which is a constant that depends on $M$ but not on $x$. Once it finds the transition, it updates the first and third tapes accordingly, and moves the first tape head according to the transition. This simulates one step of $M$.
]

#remark[
  @thm:universal-TM can be strengthened to show that there exists a universal TM that runs in time $c T(|x|) log T(|x|)$.
]

== Uncomputability

#theorem[
  There exists a function $f: {0, 1}^* -> {0, 1}^*$ that is not computable by any TM.
]<thm:uncomputable-function>

#proof[
  We can easily construct an explicit example of such a function.

  Let $f$ be defined as follows. For every binary string $x in {0, 1}^*$, let $f(x) = 1$ if the TM represented by $x$ halts on input $x$ and returns 0. Otherwise, let $f(x) = 0$ (i.e. if the TM represented by $x$ does not halt on input $x$, or if it halts and returns something else other than 0).

  Now suppose for contradiction that there exists a TM $M$ that computes $f$. Let $x_M$ be the binary string representing $M$. We have two cases:
  - If $M$ halts on input $x_M$ and returns 0, then by the definition of $f$, we have $f(x_M) = 1$. But since $M$ computes $f$, we also have $f(x_M) = M(x_M) = 0$, which is a contradiction.
  - If $M$ does not halt on input $x_M$, or if it halts and returns something other than 0, then by definition of $f$, we have $f(x_M) = 0$. But since $M$ computes $f$, we also have $f(x_M) = M(x_M) = 1$, which is a contradiction.

  So in either case, we reach a contradiction. Therefore, no TM can compute $f$.
]

#example[The halting problem][
  A more natural example of an uncomputable function is the _halting problem_, which is the function $"HALT": {0, 1}^* -> {0, 1}$ which returns 1 if the TM represented by the input string halts on that input, and returns 0 otherwise.

  If we had a TM $M_"Halt"$ that computes $"HALT"$, we could use it to compute the function $f$ defined in the proof of @thm:uncomputable-function, which is a contradiction. The idea is that we can use $M_"Halt"$ to first determine whether some TM $M_x$ halts on input $x$. If it does not halt, we can immediately return 0. If it does halt, we can simulate $M_x$ on input $x$ using the universal TM to determine what it returns.

  Therefore, the halting problem is uncomputable.
]

== The Complexity Class $class.P$

A common framework for studying the (time) complexity of problems is in terms of _languages_ and _decision problems_. A language $L$ is a subset of ${0, 1}^*$ and a decision problem is a problem that can be phrased as a question of whether a given string $x in {0, 1}^*$ belongs to some language $L$. Informally, we can think of decision problems as yes/no questions about strings.

We say that a TM $M$ _decides_ a language $L$ if $M$ computes $f_L: {0, 1}^* -> {0, 1}$ where $f(x) = 1 <=> x in L$. $f_L$ is also called the _characteristic function_ of $L$.

#definition[The class $sans("DTIME")$][
  Let $T: NN -> NN$ be a function. We define the complexity class $class.DTIME(T(n))$ as the set of languages $L$ such that there exists a TM $M$ that decides $L$ and runs in time $c T(n)$ for some positive constant $c$.
]<def:DTIME>

The D in the name $sans("DTIME")$ stands for "deterministic" since we are considering deterministic Turing Machines. We can also define the class $class.NTIME(T(n))$ in a similar way, but using non-deterministic Turing Machines instead.

Now we can try to define what we mean by "efficiently solvable" problems. A common definition is that a problem is efficiently solvable if it can be solved in polynomial time. This leads us to the following definition.

#definition[The class $class.P$][
  $class.P = union_(c in NN) class.DTIME(n^c)$.
]<def:P>

We say that some decision problems has an efficient algorithm if it is in $class.P$.

#remark[
  The definition of $class.P$ seems to depend on the choice of the model of computation (e.g. Turing Machines, RAM machines, etc.). However as we claimed earlier, any physically realisable model of computation can be simulated by a Turing Machine with at most a polynomial slowdown. Therefore, the definition of $class.P$ is robust to the choice of model of computation.
]

== The Complexity Class $class.NP$

Informally, the class $class.NP$ represents problems whose solutions can be _verified_ in polynomial time.

#definition[The class $class.NP$][
  A language $L$ is in $class.NP$ if there exists a polynomial $p(n)$ and a polynomial-time TM $M$ such that $forall x in {0, 1}^*$, $x in L$ iff $exists u in {0, 1}^p(|x|)$ such that $M(x, u) = 1$. If there exists a string $u$ such that $M(x, u) = 1$, then $u$ is called a _certificate_ of $x$. $M$ is called the _verifier_ of $L$.
]<def:NP>

#remark[
  The definition of $class.NP$ can be equivalently phrased in terms of non-deterministic Turing Machines. In particular, we can start by defining the class $class.NTIME(T(n))$ like we did for $class.DTIME(T(n))$, but using non-deterministic Turing Machines instead. Then we can define $class.NP = union_(c in NN) class.NTIME(n^c)$.
]

#remark[
  Clearly we have $class.P subset.eq class.NP$ since the certificate $u$ can be the empty string. However, it is an open question whether $class.P = class.NP$ or if $class.P$ is a strict subset of $class.NP$.
]

#example[
  TODO: Give some examples of problems in $class.NP$.
]

=== $class.NP$-completeness

Some problems in $class.NP$ have the fascinating property that if there were an efficient algorithm for them, then there would be an efficient algorithm for _every_ problem in $class.NP$. These problems can be thought of as the "hardest" problems in $class.NP$ and are called $class.NPhard$.

If furthermore this problem is also in $class.NP$, then it is called $class.NPcomplete$. In other words, $class.NPcomplete = class.NP inter class.NPhard$.

To make this more precise, we need to define what it means for one problem to be "at least as hard" as another problem. We do this using the notion of polynomial-time reductions.

#definition[Polynomial-time reductions, $class.NP$-hardness][
  Let $L_1, L_2 subset.eq {0, 1}^*$ be two languages. We say that $L_1$ is _polynomial-time reducible_ to $L_2$, denoted $L_1 <=_p L_2$, if there exists a polynomial-time computable function $f: {0, 1}^* -> {0, 1}^*$ such that for every $x in {0, 1}^*$, $x in L_1$ iff $f(x) in L_2$. The function $f$ is called a _reduction_ from $L_1$ to $L_2$.

  We say that $L in class.NPhard$ if $forall L' in class.NP, L' <=_p L$.
]<def:poly-reduction>

#lemma[
  If $L_1 <=_p L_2$ and $L_2 in class.P$, then $L_1 in class.P$. In other words, $class.P$ is closed under polynomial-time reductions.
]

#proof[
  We can construct a polynomial-time algorithm for $L_1$ as follows. Given an input $x$, we first compute $f(x)$ in polynomial time, and then run the polynomial-time algorithm for $L_2$ on input $f(x)$. The input to the algorithm for $L_2$ has size at most polynomial in the size of $x$, so the overall running time is polynomial in the size of $x$. Therefore, $L_1 in class.P$.
]

Similarly, we can easily show that if $L_1 <=_p L_2$ and $L_2 in class.NP$, then $L_1 in class.NP$. In other words, $class.NP$ is also closed under polynomial-time reductions.

#remark[
  We cannot use polynomial-time reductions to classify problems _within_ $class.P$, such as for defining a notion of $class.P$-completeness. This is because polynomial-time reductions have the same power as the class $class.P$ itself. In particular, if we define $class.P$-hardness using polynomial-time reductions, then almost every problem in $class.P$ would be $class.P$-hard, since we can solve the problem outright in the reduction itself.

  To create a theory about the internal structure of $class.P$, we need to use a more restrictive notion of reductions, such as log-space reductions.
]

#example[
  Some examples of $class.NPcomplete$ problems include:
  - The Boolean satisfiability problem (SAT): given a boolean formula, determine if there exists an assignment of truth values to the variables that make the formula evaluate to true (@thm:Cook-Levin).
  - The Hamiltonian cycle problem: given a graph, determine if there exists a cycle that visits every vertex exactly once.
  - The clique problem: given a graph and an integer $k$, determine if there exists a complete subgraph (clique) of size $k$.
]

#theorem[Cook-Levin theorem][
  The Boolean satisfiability problem (SAT) is $class.NPcomplete$.
]<thm:Cook-Levin>

#proof[
  TODO
]

== The Complexity Class $class.coNP$

Given some language $L subset.eq {0, 1}^*$, we can define its complement language $overline(L) = {0, 1}^* \\ L$.

This allows us to define the complexity class $class.coNP$ as follows.
$ class.coNP = { L subset.eq {0, 1}^* | overline(L) in class.NP }. $

Similarly to how we defined $class.NP$ in terms of certificates and verifiers, we can do the same for $class.coNP$.

#definition[The class $class.coNP$][
  A language $L$ is in $class.coNP$ if there exists a polynomial $p(n)$ and a polynomial-time TM $M$ such that $forall x in {0, 1}^*, x in L$ iff $forall u in {0, 1}^p(|x|)$ such that $M(x, u) = 1$.
]

TODO: finish section on $class.coNP$.

#emph-block[
  *Summary*:
  - The notion of _computability_ is formalised using Turing Machines. Not all functions are computable, and the halting problem is a canonical example of an uncomputable function.
  - We often work in the framework of _decision problems_ and _languages_. These decision problems can be classified into _complexity classes_, based on the resources required to solve them. The most fundamental complexity classes are $class.P$ and $class.NP$ which represent problems that can be solved in polynomial time and problems whose solutions can be verified in polynomial time, respectively. The question of whether $class.P = class.NP$ is one of the most important open questions in computer science.
  - Some problems in $class.NP$ are $class.NPhard$, meaning that they are the "hardest" problems in $class.NP$. If any $class.NPhard$ problem can be solved in polynomial time, then every problem in $class.NP$ can be solved in polynomial time. The class $class.NPcomplete$ is the intersection of $class.NP$ and $class.NPhard$.
  - $class.NP = class.P$ iff there exists a $class.NPcomplete$ problem that is in $class.P$.
  - The Cook-Levin theorem shows that the Boolean satisfiability problem (SAT) is $class.NPcomplete$.
]

= The Polynomial Hierarchy

The _polynomial hierarchy_, or $class.PH$, is a hierarchy of complexity classes that generalizes the classes $class.P$, $class.NP$, and $class.coNP$. One way to define the polynomial hierarchy is using alternating quantifiers.

== The Complexity Class $Sigma_2^P$

To motivate the study of $class.PH$, consider the following problem. We know that the problem of determining whether a graph $G$ has an independent set of size $k$ is in $class.NP$.

$ "INDSET" = { (G, k) | G "has an independent set of size" >= k }. $

This problem is in $class.NP$ because we can clearly verify a certificate (the independent set) in polynomial time. However, consider now the "exact independent set" problem:

$ "EXACT-INDSET" = { (G, k) | "The maximum independent set of" G "is of size" k }. $

Here it doesn't seem like we can verify a certificate in polynomial time. In particular, we need to verify that there _exists_ an independent set of size $k$, and that _for all_ independent sets, they are at most of size $k$.

To capture this kind of problem, we introduce the class $Sigma_2^P$.

#definition[The class $Sigma_2^P$][
  A language $L$ is in $Sigma_2^P$ if there exists a polynomial $p(n)$ and a polynomial-time TM $M$ such that

  $
    forall x in {0, 1}^*, med x in L "iff" exists u in {0, 1}^p(|x|) med forall v in {0, 1}^p(|x|) "such that" M(x, u, v) = 1.
  $
]<def:sigma-2-P>

#remark[
  $Sigma_2^P$ clearly contains both $class.NP$ and $class.coNP$ since we can construct $M$ to ignore either $u$ or $v$.
]

#example[
  The "exact independent set" problem described above is in $Sigma_2^P$ since we can take $u$ to be a independent set of size $k$, and $v$ to be any independent set. The verifier $M$ can then check that $u$ is indeed an independent set of size $k$ and that $v$ is not an independent set of size greater than $k$.
]

== The Polynomial Hierarchy

To define the polynomial hierarchy, we can define a sequence of classes $Sigma_k^P$ and $Pi_k^P$ for $k >= 0$ as follows:

#definition[The classes $Sigma_k^P$ and $Pi_k^P$][
  - $Sigma_0^P = Pi_0^P = class.P$.
  - For $k >= 1$, a language $L$ is in $Sigma_k^P$ if there exists a polynomial $p(n)$ and a polynomial-time TM $M$ such that $forall x in {0, 1}^*$,
    $
      x in L "iff" exists u_1 in {0, 1}^p(|x|) med forall u_2 in {0, 1}^p(|x|) med ... med Q_k u_k in {0, 1}^p(|x|) med M(x, u_1, ..., u_k) = 1,
    $
    where $Q_k$ is an existential quantifier if $k$ is odd and a universal quantifier if $k$ is even.
  - For $k >= 1$, a language $L$ is in $Pi_k^P$ if there exists a polynomial $p(n)$ and a polynomial-time TM $M$ such that $forall x in {0, 1}^*$,
    $
      x in L "iff" forall u_1 in {0, 1}^p(|x|) med exists u_2 in {0, 1}^p(|x|) med ... med Q_k u_k in {0, 1}^p(|x|) med M(x, u_1, ..., u_k) = 1,
    $
    where $Q_k$ is an existential quantifier if $k$ is even and a universal quantifier if $k$ is odd.
]

Note that $Sigma_1^P = class.NP$ and $Pi_1^P = class.coNP$.

We are now ready to define the polynomial hierarchy.

#definition[The polynomial hierarchy $class.PH$][
  $class.PH = union.big_(k >= 0) Sigma_k^P$.
]

#lemma[
  $class.PH = union.big_(k >= 0) Pi_k^P$.
]
#proof[
  This follows from the fact that $Sigma_k^P subset.eq Pi_(k+1)^P subset.eq Sigma_(k+2)^P$.
]

== Properties of the Polynomial Hierarchy

We believe that $class.NP != class.coNP$. We can generalize this to the conjecture that $Sigma_k^P != Sigma_(k+1)^P$ for all $k >= 0$. This is often stated as _the polynomial hierarchy does not collapse_.

If for some $k$, $Sigma_k^P = Sigma_(k+1)^P$, then we say that _the polynomial hierarchy collapses to the $k$-th level_. This also implies that $class.PH = Sigma_k^P = union.big_(k >= 0) Sigma_k^P$.

#theorem[
  - For every $k > 0$, if $Sigma_k^P = Pi_k^P$, then $class.PH = Sigma_k^P$, i.e. the polynomial hierarchy collapses to the $k$-th level.
  - If $class.P = class.NP$, then $class.P = class.PH$, i.e. the polynomial hierarchy collapses to $class.P$.
]

#proof[
  TODO
]

Every level $Sigma_k^P$ and $Pi_k^P$ have complete problems. However, $class.PH$ itself does not have any complete problems unless the polynomial hierarchy collapses.

#property[
  If there exists a language $L$ that is $class.PH$-complete, then the polynomial hierarchy collapses to some level $k$.
]
#proof[
  If $L in class.PH$ is $class.PH$-complete, then $L in Sigma_k^P$ for some finite $k$. But by definition of $class.PH$-completeness, all languages in $class.PH$ are polynomial-time reducible to $L$. Therefore, every language $L' in class.PH$ is in $Sigma_k^P$, which implies that $class.PH$ collapses to the $k$-th level.
]

#property[
  $class.PH subset.eq class.PSPACE$.
]

#corollary[
  $class.PH != class.PSPACE$ unless the polynomial hierarchy collapses to some level $k$.
]

#proof[
  $class.PSPACE$ has complete problems, but $class.PH$ does not have any complete problems unless it collapses to some level $k$.
]

#remark[
  Similar to non-deterministic Turing Machines, we can also define _alternating Turing Machines_, or ATMs which can be used to model the polynomial hierarchy.

  Recall that a non-deterministic Turing Machine accepts if there exists some sequence of non-deterministic choices that leads to acceptance. An alternating Turing Machine generalizes this by allowing both existential and universal states. Each state of the ATM is labelled as either existential or universal. The ATM accepts if there exists a sequence of choices that leads to acceptance, where the choices at existential states are existentially quantified and the choices at universal states are universally quantified.

  We can then define $class.PH$ in terms of ATMs who only have a fixed number of alternations between existential and universal states.

  We can also define classes such as $class.ATIME(T(n))$ and $class.AP = union_(c in NN) class.ATIME(n^c)$. In particular, these classes allow unbounded number of alternations between existential and universal quantifiers. We can show that $class.AP = class.PSPACE$.
]

#remark[
  Finally, it should be noted that the polynomial hierarchy can also be defined in terms of oracle Turing Machines. In particular, we have $Sigma_k^P = class.NP^(Sigma_(k-1)^P)$, and $Pi_k^P = class.coNP^(Sigma(k-1)^P)$.
]

#emph-block[
  *Summary*:
  - The polynomial hierarchy $class.PH$ is a hierarchy of complexity classes that generalizes $class.P$, $class.NP$, and $class.coNP$. It is defined using alternating quantifiers, and can also be defined in terms of alternating Turing Machines.
  - The polynomial hierarchy is believed to not collapse, i.e. $Sigma_k^P != Sigma_(k+1)^P$ for all $k >= 0$. If it does collapse, then it collapses to some level $k$.
  - Every level of the polynomial hierarchy has complete problems, but the polynomial hierarchy itself does not have any complete problems unless it collapses to some level $k$.
]

= Boolean Circuits

= Randomized Algorithms

We would like to investigate the power of Turing Machines that are allowed to make random coin tosses.

= Average Case Complexity

== Motivation

== Distributional Problems

We analyze average case complexity in the framework of _distributional problems_.
A distributional problem is a pair $(L, D)$ where $L subset.eq {0, 1}^*$ is some language and $D$ is some probability distribution.
One nuance is that the distribution is over all possible input strings ${0, 1}^*$, which is an infinite set.
One way to get around this is to instead consider ensembles of distributions $D = {D_n}$ where $D_n$ is a distribution over strings of length $n$.
Another possible way to resolve this issue is to scale the probability mass of each string by $2^abs(x)$. These two approaches are equivalent but the first one will turn out to be easier to work with.

== Average Polynomial Time

=== The Complexity Class $class.AvgP$

A naive way to define average polynomial time is to say that a distributional problem $(L, D)$ is average polynomial-time solvable if the _expected running time_ of the algorithm $A$ is polynomial in the size of the input. That is, if $A$ satisfies the following condition:
$ EE_(x tilde D_n)[t_A (x)] = "poly"(n). $

However, this definition does not seem to properly capture the notion of "efficient on average". Consider the following example. Let $(L, D)$ be a distributional problem that can be solved by some algorithm $A$ in polynomial time for $1-2^(-n)$ of the inputs of length $n$, but takes exponential time $2^n$ for the remaining $2^(-n)$ inputs. This has expected running time:
$
  EE_(x tilde D_n)[t_A (x)] & = (1-2^(-n)) dot "poly"(n) + 2^(-n) dot 2^n \
                            & = "poly"(n) + O(1).
$

Now consider some other algorithm $B$ that solves the same problem but is quadratically slower than $A$ on all inputs. That is, $t_B (x) = t_A (x)^2$. We would still expect $B$ to be considered average polynomial-time solvable, since it is only quadratically slower than $A$. However, the expected running time of $B$ is:
$
  EE_(x tilde D_n)[t_B (x)] = EE_(x tilde D_n)[t_A (x)^2] & = (1-2^(-n)) dot "poly"(n)^2 + 2^(-n) dot 2^(2n) \
                                                          & = O(2^n).
$
So $B$ would not be considered average polynomial-time solvable under this definition.

Instead, we can define average polynomial time in terms of a polynomial trade-off between the running time and fraction of inputs that the algorithm runs in polynomial time. This motivates the following definition of average polynomial time.

#definition[Average polynomial time, trade-off definition][
  An algorithm $A$ is said to run in _average polynomial time_ for a distribution $D$ if there exists some $epsilon > 0$ and some polynomial $p(n)$ such that for all $t$,
  $ Pr_(x tilde D_n)[t_A (x) >= t] <= p(n)/t^epsilon. $
]<def:AvgP>

#remark[
  This definition bears strong resemblance to Markov's inequality, which states that for a non-negative random variable $X$ and any $a > 0$, we have
  $ Pr(X >= a) <= EE[X]/a. $

  TODO: reason out what the intuitive significance of this connection is.
]

#definition[Average polynomial time, Levin's definition][
  An algorithm $A$ runs in average polynomial time iff it satisfies the following condition for some $epsilon > 0$:
  $ EE_(x tilde D_n)[t_A (x)^epsilon] = O(n). $

  Furthermore, $O(n)$ can be replaced by any polynomial in $n$.
]<def:AvgP-Levin>

This provides an alternative definition of average polynomial time that is equivalent to @def:AvgP.
Finally, we can also define the notion of average polynomial time using _errorless heuristic schemes_.

#definition[Errorless heuristic scheme][
  An _errorless heuristic scheme_ for a distributional problem $(L, D)$ is an algorithm $A(x, delta)$ that takes as input an instance $x$ and a parameter $delta in (0, 1)$, and outputs either $L(x)$ or a special symbol $bot$ indicating that it failed to solve the problem. The algorithm is allowed to fail with probability at most $delta$ over the choice of $x$ from the distribution $D_n$, where $n = |x|$.

  In particular, we say that a distributional problem $(L, D)$ is polynomial-time solvable on average if there exists an algorithm $A(x, delta)$ such that:
  - (Effectiveness) $A(x, delta)$ runs in time $"poly"(x/delta)$.
  - (Correctness) $forall x, A(x, delta) in {L(x), bot}$.
  - (Usefulness) $Pr_(x tilde D_n)(A(x, delta) = bot) < delta$
]<def:errorless-heuristic-scheme>

#theorem[The class $class.AvgP$][
  The class defined by @def:AvgP is equivalent to the class defined by @def:AvgP-Levin and the class defined by @def:errorless-heuristic-scheme.

  Such a problem is said to be in the distributional complexity class $class.AvgP$.
]
#proof[
  For equivalence between @def:AvgP and @def:AvgP-Levin, see @Bogdanov_Trevisan_2021.

  Now we show the equivalence from Levin (@def:AvgP-Levin) $->$ errorless heuristic scheme (@def:errorless-heuristic-scheme) $->$ trade off definition (@def:AvgP).

  $(==>)$: We wish to construct an errorless heuristic scheme $A'(x; delta)$ with failure probability $delta$, starting from an algorithm $A$ that runs in average polynomial time and always answers correctly. The idea is to simulate $A$ for a certain number of steps $T$ and if it does not halt in that time, we output $bot$.

  We choose $T$ such that $Pr_(x tilde D_n)(A'(x; delta) = bot) = Pr_(x tilde D_n)(t_A (x) > T) < delta$.
  By Markov's inequality (@thm:Markov-inequality), we have
  $
    Pr_(x tilde D_n)(t_A (x) > T) = Pr_(x tilde D_n)(t_A (x)^epsilon > T^epsilon) = EE[t_A (x)^epsilon]/T^epsilon = (C n)/T^epsilon < delta
  $
  for some constants $C > 0$ and $epsilon > 0$. Therefore we can choose $T = ((C n)/delta)^(1/epsilon)$.

  $(<==)$: We start by running the errorless heuristic scheme $B(x; delta)$ for $delta = 1/2$. If it returns an answer, we return it. Otherwise, we run it again for $delta = 1/4$, then $delta = 1/8$, and so on, until it returns an answer. Let $k$ be the number of times we run the algorithm before it returns an answer. Then for a fraction $delta$ of the inputs, we have $k <= log(1/delta)$ and a running time of
  $ p(2 n) + p(4 n) + ... + p(2^k n) < k p(2^k n) <= log(1/delta) p(n/delta) = "poly"(n/delta), $
  up to logarithmic overhead for some polynomial $p$. It is easy to verify that this algorithm runs in average polynomial time according to @def:AvgP.
]

=== The Complexity Class $class.AvgBPP$

It turns out that the final definition of $class.AvgP$ using errorless heuristic schemes is the easiest to generalize

We can relax the condition that the algorithm $A$ is errorless, and allow it to make bounded errors. This gives us the class $class.AvgBPP$.

#definition[The class $class.AvgBPP$][
  A distributional problem $(L, D)$ is in $class.AvgBPP$ if there exists a randomized algorithm $A(x; delta)$ such that:
  - (Effectiveness) $A(x; delta)$ runs in time $"poly"(x/delta)$.
  - (Correctness) $forall x in "Supp"(D_n), Pr_A (A(x; delta) in.not {L(x), bot}) <= 1/4$.
  - (Usefulness) $Pr_(x tilde D_n)(Pr_A (A(x; delta) = bot) >= 1/4) < delta$.
  For the final condition, note that the outer probability is over the choice of $x$ from the distribution $D_n$, while the inner probability is over the internal coin tosses of $A$.

  The algorithm $A$ is also called a _randomized errorless heuristic scheme_ for $(L, D)$. In this case, "errorless" refers to the proportion of inputs for which the algorithm fails (which can be made arbitrarily small), rather than the internal randomness of the algorithm.
]<def:AvgBPP>

When working with randomized algorithms, we will use Hoeffding's inequality quite often.
This inequality gives us an exponential bound on the probability of large deviations of the sum of independent random variables from its expected value.
See @thm:Hoeffding-inequality for a formal statement of the inequality.

Note that just like in the definition of $class.BPP$, the constant $1/4$ is arbitrary and can be any constant bounded away from $1/3$, as shown by the following lemma.

#lemma[Downward amplification for $class.AvgBPP$ @Itsykson_2010][
  Suppose that for some positive $c < 1/3$, $A(x; delta)$ satisfies:
  - (Effectiveness) $A(x; delta)$ runs in time $"poly"(x/delta)$.
  - (Correctness) $forall x in "Supp"(D_n), Pr_A (A(x; delta) in.not {L(x), bot}) < c$
  - (Usefulness) $Pr_(x tilde D_n)(Pr_A (A(x; delta) = bot) >= c) < delta$.

  Then these conditions can be strengthened to any fixed positive internal threshold, or to an exponentially small threshold $2^(-q(n))$ where $q(n)$ is any polynomial, while preserving polynomial runtime and the exceptional-input bound $delta$.
]<lem:AvgBPP-amplification>

#proof[
  We construct the scheme $B(x; delta)$ as follows.
  On input $x$ with length $n=abs(x)$, we run the algorithm $A(x; delta)$ independently $m$ times and return the most frequent answer among ${bot, 0, 1}$, breaking ties arbitrarily.

  Set $gamma = 1/3 - c > 0$. The key observation is that if some output symbol has a single-run probability below $c$, then the probability that it wins the plurality vote is at most $e^(-2 m gamma^2)$. Indeed, to win, it must occur at least one third of the runs. Its expected frequency is below $c$ so this requires an upward deviation of at least $gamma$. The bound then follows from Hoeffding's inequality.

  We now apply this observation to the correctness and usefulness conditions.

  For correctness, the wrong boolean answer has probability below $c$. Therefore, we have
  $ Pr_B (B(x; delta) in.not {L(x), bot}) = Pr_B (B(x; delta) = 1 - L(x)) <= e^(-2 m gamma^2). $

  For usefulness, we apply the same argument to the probability of returning $bot$. So on any input $x$ for which $Pr_A (A(x; delta) = bot) < c$, we have $Pr_B (B(x; delta) = bot) <= e^(-2 m gamma^2)$. So for any target threshold $epsilon$ satisfying $e^(-2 m gamma^2) < epsilon$, we have the inclusion
  $ {x : Pr_B (B(x; delta) = bot) >= epsilon} subset.eq {x : Pr_A (A(x; delta) = bot) >= c}. $
  Taking probabilities over $x tilde D_n$ gives us the bound on the exceptional-input mass.

  Finally, we can choose $m$ in order to achieve:
  - a fixed target threshold $0 < epsilon < 1$: choose $m$ to be any integer $m > log(1/epsilon)/(2 (1/3 - c)^2)$.
  - an exponentially small target threshold $2^(-q(n))$: chose $m$ such that $m(n) > (q(n) log 2)/(1/3 - c)^2$.

  Effectiveness is clear since $B$ runs in the running time of $A$ multiplied with either a constant or a polynomial in $n$.
]

#remark[
  Note that unlike for worst-case $class.BPP$, we cannot pick the correctness and usefulness conditions to be any constant $c in (0, 1/2)$. This is because we are working with three-output algorithms: it can either answer correctly, incorrectly, or give up. So a wrong answer probability below $1/2$ does not imply that the correct answer is more likely than the incorrect answer.

  Explicitly, we can construct the following counterexample.
  The machine $B(x; delta)$ flips three coins generating $2^3 = 8$ possible outcomes, and returns the following answers regardless of the input $x$.
  $ Pr(B(x; delta) = 0) = Pr(B(x; delta) = 1) = 3/8 quad "and" quad Pr(B(x; delta) = bot) = 1/4. $

  This would satisfy the conditions from @def:AvgBPP with the constant $1/4$ replaced by $2/5$. In particular, we have:
  - (Effectiveness) Runs in constant time so trivial.
  - (Correctness) $Pr_B (B(x; delta) in.not {L(x), bot}) = 3/8 <= 2/5$
  - (Usefulness) $Pr_(x tilde D_n)(Pr_B (B(x; delta) = bot) >= 2/5) = 0 < delta$.

  So this would recognize any language $L$, but clearly not every language $L$ is in $class.AvgBPP$.
]

=== The Complexity Class $class.distNP$

TODO: $class.distNP := (class.NP, class.PComp)$.

== A Complete Problem for $class.distNP$

We introduce the _bounded halting problem_ which is complete for problems in $class.distNP$.

$ "BH" = {(M, x, 1^t) | M "is a Turing Machine that accepts x in time" <= t}. $

We pair this with the _approximately_ uniform distribution $U^"BH"$ and claim that the pair $("BH", U^"BH")$ is $class.distNP$-complete.

TODO: precise statement and theorem.

#proof[
  TODO
]

== A Complete Problem for $(class.NP, class.PSamp)$

// The key idea in constructing a complete problem for $(class.NP, class.PSamp)$ is to construct a _universal distribution_ which dominates all polynomial-time samplable distributions. This is done by enumerating all polynomial-time samplable distributions and assigning them a probability mass that decreases exponentially with the index of the distribution in the enumeration. One easy way to do this is to encode all such distributions as binary strings, and then assign a probability mass of $2^(-abs(S))$ to each sampler $S$.
//
// We have the following theorem:
// #theorem[Universal distribution][
//   There exists a distribution $U in class.PSamp$ such that every distribution $D in class.PSamp$ is dominated by $U$.
//   In other words, for every distribution $D in class.PSamp$, we have the following:
//   $ forall x in {0,1}^n, quad U_n (x) <= "poly"(n) D_n (x), $
//
//   for some polynomial $"poly"(n)$ that depends on $n$ and on $D$.
// ]
//
// #proof[
//   We prove this by explicitly constructing such a distribution $U$.
//
//   We assume that every binary string represents a valid polynomial-time sampler. We then sample the distribution $U$ as follows.
//   We first sample a binary string $S$ from the distribution $2^(-abs(S))$. We then run the sampler $S$ to obtain a sample from the distribution $D_S$ that is sampled by $S$. We claim that the resulting distribution $U$ dominates all polynomial-time samplable distributions.
//
//   Let $D in class.PSamp$ be a polynomial-time samplable distribution. Then there exists a binary string $S_D$ that encodes a polynomial-time sampler for $D$. The probability of sampling $S_D$ from the distribution $2^(-abs(S))$ is at least $2^(-abs(S_D))$. Therefore, for every $x in {0, 1}^n$, we have
//   $ U_n (x) >= 2^(-abs(S_D)) D_n (x). $
// ]

== A Complete Problem for $class.AvgBPP$

There is currently no known complete problem for $class.BPP$ (although of course if $class.P = class.BPP$, then every $class.P$-complete problem is also $class.BPP$-complete). So somewhat surprisingly, we do know of a complete problem for the distributional class $(class.AvgBPP, class.PSamp)$#footnote[The notation $(class.AvgBPP, class.PSamp)$ denotes the distributional complexity class containing all $(L, D)$ in $class.AvgBPP$ where $D in class.PSamp$.], due to @Itsykson_2010.

Recall that the main obstacle to finding a complete problem for $class.BPP$ is the absence of an efficient enumeration of all bounded error probabilistic Turing Machines.
A language $L$ is in $class.BPP$ if there exists a probabilistic Turing Machine $M$ that accepts $x$ with probability at least $2/3$ if $x in L$, and accepts $x$ with probability at most $1/3$ if $x in.not L$. Thus there is a gap of $1/3$ between the acceptance and rejection probabilities. Since an arbitrary probabilistic Turing Machine can have some acceptance or rejection probability that lies somewhere in this gap for some inputs, not all probabilistic Turing Machines decide languages in $class.BPP$.
One way around this is to consider promise-$class.BPP$ instead, where we only consider inputs that are promised to have an acceptance or rejection probability that is bounded away from $1/2$.

So the problem is that some probabilistic Turing Machines are "troublesome" in that they do not have a clear majority answer for some inputs. In the distributional setting, we can take advantage of the distribution to construct a problem such that these "troublesome" machines are assigned a very small probability.

The remainder of this section is devoted to describing a complete problem for $(class.AvgBPP, class.PSamp)$, largely based on @Itsykson_2010 but with some major simplifications and modifications.#footnote[
  In particular, the original paper uses a more complicated sampling procedure as well as more restrictions on the language $C$.
]

=== Reductions for $(class.AvgBPP, class.PSamp)$

Completeness can only be defined with respect to some notion of reduction.
We define a notion of deterministic, distributional Turing reduction for problems $(L, D)$ and $(L', D')$.

#definition[Deterministic Turing reduction][
  A distributional problem $(L, D)$ is _errorlessly reducible_ to a problem $(L', D')$ if $exists$ a deterministic polynomial-time Turing Machine $M(x; delta)$ equipped with an oracle for $L'$ such that:
  - (Effectiveness) $M(x; delta)$ runs in time $"poly"((|x|)/delta)$.
  - (Correctness) $forall x in "supp"(D), med M(x; delta) in {L(x), bot}$.
  - (Usefulness) $forall n, med Pr_(x tilde D_n)(M(x; delta) = bot) < delta$.
  - (Domination) There exists a polynomial $p(n)$ and a sequence of subsets $E_n subset.eq {0, 1}^n$ of small measure $D_n (E_n) < delta$ such that
    $
      forall y in {0, 1}^*, sum_(x in {0, 1}^* \\ E_n) "Ask"_(M, delta)(x, y) D_n (x) <= p(n/delta) D'_(m(x, delta)) (y),
    $
    where $"Ask"_(M, delta)(x, y)$ = 1 if $M(x; delta)$ queries the oracle for a string $y$ and 0 otherwise. $E_n$ can informally be thought of as the set of "bad" inputs for which the reduction does not work, and the domination condition ensures that these bad inputs do not have too much probability mass under the distribution $D_n$.

  If $(L, D)$ is errorlessly reducible to $(L', D')$, we write $(L, D) <=_T (L', D')$.
]<def:deterministic-turing-reduction-avgP>

#remark[
  The domination condition is reminiscent of the notion of _domination_ in the Levin-style many-to-one reductions for distributional problems.
  The difference here is that since we are using Turing reductions, the domination condition should be applied to the cases where we query the oracle, rather than on the inputs themselves.
]

This notion of reduction is relevant to $class.AvgBPP$ because of the following closure property.

#lemma[
  $class.AvgP$ is closed under reductions as defined in @def:deterministic-turing-reduction-avgP.
  In other words, if $(L, D) <=_T (L', D')$ and $(L', D') in class.AvgP$, then $(L, D) in class.AvgP$.
]<lem:AvgP-reduction-closure>

#remark[
  Similar to how $class.P$ is closed under polynomial-time Turing reductions (since $class.P = class.P^class.P$), $class.AvgP$ is closed under deterministic distributional polynomial-time Turing reductions.

  This is in contrast to classes like $class.NP$ which are not closed under polynomial-time Turing reductions, since this would correspond to the class $class.P^class.NP$ which is strictly bigger than $class.NP$ unless the polynomial hierarchy collapses.
]

#remark[
  For the completeness result, we only need reduction-closure for $class.AvgP$ rather than $class.AvgBPP$. This is because we want to show that there is some complete problem $(C, R) in (class.AvgBPP, class.PSamp)$ such that:
  - If $(L, D) in (class.AvgBPP, class.PSamp)$, then $(L, D) <=_T (C, R)$.
  - If $(C, R) in (class.AvgP, class.PSamp)$, then $(L, D) in (class.AvgP, class.PSamp)$.
  The last statement follows from the first statement and the closure property of $class.AvgP$ under reductions, and is sufficient to show that $(C, R)$ is complete for $(class.AvgBPP, class.PSamp)$.
]

#proof[Proof of @lem:AvgP-reduction-closure][
  Let $(L', D')$ be solvable by algorithm $A'(x; delta)$ in $class.AvgP$ and $T(x; delta)$ be the errorless reduction of $(L, D)$ to $(L', D')$, where $T$ has oracle access to $L'$.
  The running time of $A'(x; delta)$ is bounded by a polynomial $q(abs(x)/delta)$ and the number of oracle queries of $T(x; delta)$ is bounded by a polynomial $f(abs(x)/delta)$. Consider the sequence of lengths of queries $k_1, k_2, ..., k_f(abs(x)/delta)$ on the input length $n$.

  We now define algorithm $A(x; delta)$ which solves $(L, D)$ as follows. Execute $T(x; delta/3)$ and simulate $A'(y, epsilon(abs(x), delta))$ instead of an oracle query $y$, where $epsilon(n, delta) = delta/(3 p(n/delta) f(n/delta))$.
  If $A'$ outputs $bot$, then $A$ outputs $bot$. The probability of returning $bot$ is bounded by:
  $
    Pr_(x tilde D_n)(A(x; delta) = bot)) <= Pr_(x tilde D_n)(T(x; delta/3) = bot) + D_n (E_n) + sum_(x in {0, 1}^n \\ E_n \ y in {0,1}^n \ A'(y; epsilon(n, delta)) = bot) "Ask"_(T, delta)(x, y) D_n (x) \
    <= delta/3 + delta/3 + sum_(x in {0,1}^n \ E_n) sum_(i=1)^(f(n/delta)) sum_(y in {0,1}^(k_i) \ A'(y; epsilon(n, delta)) = bot) "Ask"_(T, delta) (x,y) D_n (x).
  $

  Using the domination condition, we can bound the last term which gives us
  $
    Pr_(x tilde D_n) (A(x; delta) = bot) & <= (2 delta)/3 + sum_(i = 1)^(f(n/delta)) sum_(y in {0,1}^(k_i) \ A'(y; epsilon(n, delta)) = bot) p(n/delta) D'(y) \
    & = (2 delta)/3 + sum_(i=1)^(f(n/delta)) p(n/delta) Pr_(y tilde D'_(k_i)) (A'(y; epsilon(n, delta)) = bot) \
    &< (2 delta)/3 + sum_(i = 1)^(f(n/delta)) p(n/delta) epsilon(n, delta) = (2 delta)/3 + f(n/delta) delta/(3 f(n/delta)) = delta.
  $

  This completes the proof.
]

=== The Complete Language

We introduce some arbitrary parameter $0 < epsilon < 1/10$ with the following interpretation:
- $lambda = 5 epsilon$: probability of $bot$ above which we return the fallback bit,
- $a_0 = 1-5 epsilon$: boundary used in the correctness argument,
- $a_1 = 1-4 epsilon$: threshold for decision algorithm,
- $a_2 = 1-3 epsilon$: boundary for statistically bad inputs,
- $a_3 = 1-2 epsilon$: acceptance threshold of the distribution sampler,
- $a_4 = 1-epsilon$: probability guaranteeing that the sampler accepts with high probability.
The actual values of these parameters is not so important#footnote[The values used in the original paper by Itsykson @Itsykson_2010 can be recovered by setting $lambda = 1/4$ and $epsilon = 1/20$.], as long as they satisfy the following inequality:
$ lambda < 1/2 < a_0 < a_1 < a_2 < a_3 < a_4 < 1. $

We will now describe a complete distributional problem $(C, R)$ for $(class.AvgBPP, class.PSamp)$.

Let $M^(<=m)$ denote the probabilistic Turing Machine $M$ that is restricted to run for at most $m$ steps. If $M$ has not halted after $m$ steps, it outputs the failure symbol $bot$.

Let $"freq"(M(x))$ denote the most frequent output of $M$ on input $x$ over all possible internal coin tosses of $M$, and let $p(M(x))$ be the probability of $"freq"(M(x))$.

All strings in $C$ have the form $(M, y, 1^m, b, S, 1^s)$, where:
- $M$ is a probabilistic Turing Machine,
- $y$ is an input string to $M$,
- $m$ is the maximum steps that $M$ can take,
- $b in {0, 1}$ is the answer that would be used instead of $bot$ for the machine $M^(<=m)$,
- $S$ is the encoding of a sampler,
- $1^s$ is the maximum steps that $S$ can take.
The language $C$ is defined by the following characteristic function:
$
  C(M, y, 1^m, b, S, 1^s) = cases(b &"if" quad Pr_M (M^(<=m)(y) = bot) >= lambda",", "freq"(M^(<=m)(y)) quad &"if" quad Pr_M (M^(<=m)(y) = bot) < lambda.)
$

In particular, we can decide $C$ by a deterministic algorithm simply by checking every possible sequence of coin tosses of $M^(<=m)$ to determine the most frequent output.

We now introduce a sampling algorithm $R$, which we claim satisfies the condition that $(C, R) in (class.AvgBPP, class.PSamp)$.
#algorithm[The sampling algorithm $R$][
  + Generate a string $w$ of length $n$ and interpret it as $(M, y, r, b, S, sigma)$, where $b in {0, 1}$. If $w$ is not of this form, return $w$.
  + Run the sampler $S^(<=abs(sigma))(1^abs(y))$ to obtain $x$. If it fails to output a string of length $abs(y)$, return $1^n$.
  + Run $M^(<=abs(r))(x)$ for $K_R(n) = ceil((5 n ln 2)/(2 epsilon^2))$ times. If neither 0 or 1 is returned at least $a_3$ of the time, return $1^n$.
  + Otherwise, return $(M, x, 1^abs(r), b, S, 1^abs(sigma))$.
]<alg:sampling-algorithm-R>

Let $H$ be the distribution ensemble generated by the sampling algorithm $R$.

#lemma[Sampling lemma][
  The sampler $R$ runs in polynomial time and satisfies the following properties:
  + Small probability of bad inputs:
    for every well-formed input, if $p(M^(<=m) (x)) <= a_2$, then $R_n (z) <= 2^(-4n)$.
  + Domination of good inputs:
    let $S$ be a sampler for $D$, and assume $S(1^abs(x))$ always halts within $s$ steps.
    Then if $p(M^(<=m) (x)) >= a_4$, then $R_n (z) >= 1/2 D_abs(x) (x) 2^(-abs(M) - abs(S) - 1- h)$, where $h$ is the encoding overhead for the 6-tuple.
  + Membership in $class.AvgBPP$:
    the distributional problem $(C, H)$ is in $class.AvgBPP$.
]<lem:sampling-lemma>

#proof[Proof of Part 1][
  Fix $z = (M, x, 1^m, b, S, 1^s)$ such that $p(M^(<=m)(x)) <= a_2$. Let $hat(p)_c$ denote the empirical frequency of $c in {0,1}$ in step 3 of @alg:sampling-algorithm-R.

  Since $p_c (M^(<=m)(x)) <= a_2$ for both binary answers, and the acceptance threshold satisfies $a_3 - a_2 = epsilon$, Hoeffding's inequality gives us that
  $ Pr[hat(p)_c >= a_3] <= e^(-2 epsilon^2 K(n)). $

  Therefore, the probability that step 3 in $R_n$ accepts is given by the union bound over the two binary answers:
  $ Pr["step 3 accepts"] <= 2e^(-2 epsilon^2 K(n)) <= 2e^(-5n ln 2) = 2^(1-5n)<=2^(-4n). $

  The last inequality follows from the fact that $n >= 1$ for all well-formed strings $z$.
  The only way for the sampler $R_n$ to output the well-formed string $z$ is for step 3 to accept, so we have:
  $ R_n (z) <= 2^(-4n). $
]

#proof[Proof of Part 2][
  Fix $z = (M, x, 1^m, b, S, 1^s)$ such that $p(M^(<=m) (x)) >= a_4$.
  We can derive a lower-bound for $R_n (z)$ by considering a particular family of random choices made by $R$.

  First, consider the event that the uniformly generated string $w$ has the form $w=(M, y, r, b, S, sigma)$ where $abs(y)=abs(x), abs(r)=m, abs(sigma)=s$, and the descriptions $M$, $S$, and bit $b$ agree with those of $z$. Since the tuple has an encoding overhead of $h$, the total length is:
  $ n = abs(M) + abs(x) + m + 1 + abs(S) + s + h. $

  There are exactly $2^(abs(x) + m + s)$ such strings $w$. Hence, the probability of this event is:
  $ Pr["specified tuple components"] = 2^(abs(x) + m + s - n) = 2^(-abs(M) - abs(S) - 1 - h). $

  Conditional on this event, $S$ outputs $x$ with probability $D_abs(x)(x)$.
  Finally, we bound the probability of passing the test in step 3. Since $p(M^(<=m)(x)) >= a_4 = a_3 + epsilon$, Hoeffding's inequality implies that step 3 accepts with probability
  $ Pr["step 3 accepts"] >= 1 - e^(-2 epsilon^2 K(n)) >= 1-2^(-5n) >= 1/2. $

  Combining these three events, we have that
  $ R_n (z) >= 1/2 D_abs(x)(x) 2^(-abs(M) - abs(S) - 1 - h). $
]

#proof[Proof of Part 3][
  We construct a randomized errorless heuristic scheme $A(z; delta)$ satisfying the conditions of @def:AvgBPP, solving the distributional problem $(C, H)$.

  Let $n = abs(z)$ and choose $K_A = ceil((ln 64)/(2 epsilon^2))$. The algorithm runs as follows:
  - If $delta <= 2^(-n)$, enumerate all random choices of $M^(<=m)(y)$, calculate its exact probability, and return $C(z)$.
  - If $delta > 2^(-n)$, we execute $M^(<=m)(y)$ independently for $K$ times. Return $c in {0, 1}$ if it appears in at least $a_1$ fraction of the executions, and return $bot$ otherwise.

  We now show that this algorithm satisfies the conditions of @def:AvgBPP.

  - (Effectiveness) In the randomized branch, $K_A$ is constant and each simulation takes polynomial time in $n$.

    In the deterministic branch, the runtime of $M$ is bounded by $m$ steps so can depend on at most $m$ coin flips. There are therefore at most $2^m$ possible sequences of coin flips. Simulating each sequence still takes polynomial time in $n$, so the total runtime is $t(z; delta) <= 2^m "poly"(n)$.

    Since $m < n$, we have $2^m < 2^n < 1/delta$. So $t(z; delta) <= 2^m "poly"(n) < 1/delta "poly"(n) = "poly"(n/delta)$.

  - (Correctness) The deterministic branch always returns the correct answer $C(z)$. Consider the randomized branch. Write $p = p(M^(<=m)(x))$.

    If $p <= a_0$, every binary answer has true probability at most $a_0$. Using the Chernoff-Hoeffding bound with $a_1 - a_0 = epsilon$, we have
    $ Pr[A(z; delta) != bot] <= 2 e^(-2 epsilon^2 K_A) <= 1/32. $
    In particular, the probability of an incorrect binary answer is at most $1/32$.

    If $p > a_0 = 1 - lambda$, then $Pr(M^(<=m)(x) = bot) <= 1 - p < lambda$. Hence $C(z)$ is the most frequent binary answer. The other binary answer has probability at most $1-p < lambda$ which is at least $epsilon$ below the threshold $a_1$. Thus,
    $ Pr[A(z; delta) in.not {C(z), bot}] <= e^(-2 epsilon^2 K_A) <= 1/64. $

    So for every input,
    $ Pr[A(z; delta) in.not {C(z), bot}] < 1/4. $

  - (Usefulness) Suppose $p(M^(<=m)(x)) > a_2$. Since $a_2 - a_1 = epsilon$, Hoeffding's inequality gives
    $ Pr[A(z; delta) = bot] <= e^(-2 epsilon^2 K_A) <= 1/64 < 1/4. $

    Therefore, in the randomized branch, the set of inputs on which the probability of outputting $bot$ is at least $1/4$ is contained in the set of inputs
    $ Z_n = {z in {0,1}^n : z "is well-formed and" p(M^(<=m)(x)) <= a_2}. $

    But by part 1 of the sampling lemma,
    $ R_n (Z_n) = sum_(z in Z_n) R_n (z) <= 2^n dot 2^(-4 n) = 2^(-3n). $

    Since we are in the branch where $delta > 2^(-n)$, we have
    $ R_n (Z_n) <= 2^(-3n) < delta. $

    In the deterministic branch, the algorithm never outputs $bot$ so usefulness holds trivially.

  Hence $A(z; delta)$ satisfies the conditions of @def:AvgBPP, and $(C, H) in class.AvgBPP$.
]

Part 1 of the sampling lemma establishes membership in $class.AvgBPP$ since it bounds the probability of "bad" inputs.
Part 2 of the sampling lemma establishes the domination condition, which is used in the proof of completeness.

#theorem[
  $(C, H)$ is complete for $(class.AvgBPP, class.PSamp)$ under deterministic Turing reductions as defined in @def:deterministic-turing-reduction-avgP.
]

#proof[
  Consider some distributional problem $(L, D) in (class.AvgBPP, class.PSamp)$. Let it be solvable by a randomized errorless heuristic scheme $M(x; delta)$ with running time bounded by some polynomial $g(abs(x)/delta)$. Let $D$ be generated by a sampler $S$ that runs in time bounded by some polynomial $q(n)$.

  Choose some constant $eta$ satisfying $0 < eta < (lambda - 4 epsilon)/2 = epsilon/2$. We can then assume that $M$ has the following properties:
  - (Effectiveness) $M(x; delta)$ runs in time $"poly"(abs(x)/delta) = g(abs(x)/delta)$.
  - (Correctness) $forall x, Pr_M (M(x; delta) in.not {L(x), bot}) <= eta$.
  - (Usefulness) $forall n, Pr_(x tilde D_n)(Pr_M (M(x; delta) = bot) >= eta) < delta$.
  Note that we can always reduce the error probability of $M$ to be at most $eta$ due to @lem:AvgBPP-amplification.

  We now describe a deterministic polynomial-time Turing reduction $T$ that makes two queries to an oracle for $C$ for $z_(b in {0,1}) = (M(med dot med; delta), x, 1^g(abs(x)/delta), b, S, 1^q(abs(x)))$. If the answers of the oracle are different, return $bot$. Otherwise, return the answer of the oracle.

  We now verify that this satisfies the conditions of a reduction according to @def:deterministic-turing-reduction-avgP.

  - (Effectiveness) The reduction $T$ runs in polynomial time since it only makes two queries to the oracle with an query size of $O(g(abs(x)/delta) + q(abs(x))) = "poly"(abs(x)/delta)$ and does some postprocessing in constant time.
  - (Correctness) Fix $x in "supp"(D)$. Recalling the definition of $C$, we have:

    $ C(z_0) != C(z_1) quad <==> quad Pr_M (M(x) = bot) >= lambda. $ <eq:correctness-reduction>

    Suppose the reduction does not return $bot$. Then $C(z_0) = C(z_1)$ which from @eq:correctness-reduction implies that $Pr_M (M^(<=m)(y)=bot) < lambda$.

    By the correctness condition on $M$, we have that $Pr_M (M(x)=1-L(x)) <= eta$. Therefore,
    $ Pr_M (M(x) = L(x)) = 1 - Pr_M (M(x) = bot) - Pr_M (M(x) = 1 - L(x)) > 1 - lambda - eta. $

    Our choice of $eta$ implies that $1-lambda-eta > 1 - 5 epsilon - epsilon/2 = 9/2 epsilon > eta$. Therefore, the most frequent binary answer of $M(x)$ is $L(x)$.

    So we have that
    $ T(x; delta) in {L(x), bot}. $
  - (Usefulness) By @eq:correctness-reduction, the reduction outputs $bot$ exactly when $Pr_M (M(x) = bot) >= lambda$. Since our choice of constants guarantee that $eta < lambda$, we have

    $
      Pr_(x tilde D_n)(T(x; delta) = bot) = Pr_(x tilde D_n)(Pr_M (M(x) = bot) >= lambda) <= Pr_(x tilde D_n)(Pr_M (M(x) = bot) >= eta) < delta,
    $
    where the last inequality follows from the usefulness condition on $M$.
  - (Domination) The last step is to prove domination, in which we will use Part 2 of the sampling lemma (@lem:sampling-lemma)

    Pick $E_n = {x in {0,1}^n : Pr_M (M(x) = bot) >= eta}$. By usefulness of $M$, we have $D_n (E_n) < delta$. We will now show that oracle queries made on inputs outside $E_n$ have sufficiently large probability under $H_n$.

    Fix $x in "supp"(D_n \\ E_n)$. Since $x in.not E_n$, we have $Pr_M (M(x) = bot) < eta$. By correctness of $M$, we have $Pr_M (M(x) = 1 - L(x)) < eta$. Therefore,
    $ Pr_M (M(x) = L(x)) = 1 - Pr_M (M(x) = bot) - Pr_M (M(x) = 1 - L(x)) > 1 - 2eta. $

    Recall that $eta < epsilon/2$ and that $a_4 = 1-epsilon$. So $p(M^(<=m)(x)) > a_4$.

    Now use Part 2 of the sampling lemma to both $z_0$ and $z_1$ to get
    $ R_abs(z_b) >= 1/2 D_n (x) 2^(-abs(M_delta) - abs(S) - 1 - h), $
    or equivalently,
    $
      D_n (x) <= P(n; delta) R_abs(z_b) (z_b) quad "where" quad P(n; delta) = 2^(abs(M_delta) + abs(S) + 2 + h).
    $<eq:domination-upper-bound>

    We claim that $P(n; delta)$ is bounded by a polynomial in $n/delta$. Indeed:
    - $S$ is fixed so $2^abs(S)$ is constant.
    - $M_delta$ satisfies $abs(M_delta) = O(1 + log(1/delta))$ (TODO: justify this)
    - The time bound in $m$ is polynomial in $n/delta$ so the encoding overhead $2^h$ is also polynomially bounded in $n/delta$.

    Therefore, we have $P(n; delta) = "poly"(n/delta)$. It remains to be shown that this pointwise bound implies the domination condition.

    Fix an arbitrary oracle query $z$. If $z$ is never queried by the reduction on inputs of length $n$, then
    $ sum_(x in {0,1}^n \\ E_n) "Ask"_(T,delta)(x,z) D_n(x) = 0. $

    Otherwise, $z$ is either $z_0$ or $z_1$ for some input $x$. In particular, $z$ uniquely determines $x$ because $x$ is part of the tuple $z$. Hence there is at most one $x in {0,1}^n$ such that $"Ask"_(T,delta)(x,z) = 1$. If $x in.not E_n$, then by @eq:domination-upper-bound we have
    $ sum_(x in {0,1}^n \\ E_n) "Ask"_(T,delta)(x,z) D_n(x) <= P(n;delta) R_abs(z)(z), $
    which is exactly the domination condition.

  Hence $T$ is valid deterministic polynomial-time Turing reduction from some arbitrary $(L, D) in (class.AvgBPP, class.PSamp)$ to $(C, H)$. Since $(C, H)$ is also in $(class.AvgBPP, class.PSamp)$, we conclude that $(C, H)$ is complete for $(class.AvgBPP, class.PSamp)$.
]

#remark[
  We can ask how much we can weaken the notion of reduction and still have $(C, H)$ be complete for $(class.AvgBPP, class.PSamp)$. In particular, we can ask whether $(C, H)$ is complete under Levin-style many-to-one reductions. This is an open question.

  On the other hand, polynomial-time seems to be a lower bound on the time complexity of the reduction, at least in this construction, since the oracle queries themselves are polynomial-sized.
]

#remark[
  The quantum analogue in @sec:avgbqp-completeness starts from the circuit-acceptance construction in Appendix C. Exact state-vector simulation replaces enumeration at very small tolerances, but the main change is in the sampler: to keep it classical, we replace the circuit filter with a randomly chosen threshold.
]

== Closing Remarks on Average Case Complexity

#emph-block[
  *Summary*:
  - Average case complexity is a framework for studying the complexity of problems under some distribution over the inputs. The central objects of study are _distributional problems_ $(L, D)$, where $L$ is a language and $D$ is an ensemble of distributions over the inputs.
  - Defining average polynomial time as expected polynomial time is not sufficient, since it is not independent of the underlying computational model. Instead, we can define average polynomial time in terms of a trade-off between the running time and fraction of inputs in which the algorithm runs in that time. This leads to the definition of the class $class.AvgP$.
  - Another way to define average polynomial time is in terms of _errorless heuristic schemes_, which are algorithms that can either output the correct answer or a special failure symbol $bot$, and are allowed to fail with some small arbitrarily small fraction of inputs. This definition can be more easily extended to average-time randomized algorithms, leading to the class $class.AvgBPP$.
  - Distributional classes of specific interest is $(class.NP, class.PComp)$ and $(class.NP, class.PSamp)$. An open question is whether either of these two classes are contained in $class.AvgP$. Furthermore, complete problems for these two classes are known, and are based on the bounded halting problem.

    If we can show that either of these two classes are contained in $class.AvgP$, then it would imply that $(class.NP, class.PComp)$ and $(class.NP, class.PSamp)$ collapse to $(class.AvgP, class.PComp)$ and $(class.AvgP, class.PSamp)$ respectively.
  - Despite no known problem for either $class.BPP$ or $class.AvgP$, curiously there is a complete problem for $(class.AvgBPP, class.PSamp)$. The complete problem is based on the bounded halting problem and relies on a sampling algorithm that generates inputs that cluster around machines that have a clear majority answer (i.e. the "troublesome" machines that do not have a clear majority answer are assigned a very small probability). This ensures that we can estimate the answer of the machine with high probability.

    If we can show that this problem is in $class.AvgP$, then it would imply that $(class.AvgBPP, class.PSamp)$ collapses to $(class.AvgP, class.PSamp)$.
]

= Random Graphs

_This section is based on 'Distributional Analysis' by T. Roughgarden, published in @Roughgarden_2021 _

One well-studied model of random graphs is the Erdős–Rényi model. This is a family ${cal(G)_(n,p)}$ of distributions on graphs, where $n$ is the number of vertices and $p$ is the probability of an edge existing between any two vertices. In this model, each edge is included in the graph independently with probability $p$.

A sample from a distribution $cal(G)_(n,p)$ is some graph $G=(V,E)$ where $abs(V)=n$ and each of the $binom(n, 2)$ possible edges is included with probability $p$. The case of $p=1/2$ is the uniform distribution over $n$-vertex graphs.

However, it will turn out that the uniform distribution is rarely useful for average-case analysis, since it is often not possible to take advantage of the structure of the input.

== Planted Graph Models

Since uniform distribution is not very fruitful for average-case analysis, we will instead consider distributions that are _planted_ with some structure.

#example[Planted bijection][
  TODO
]

#example[Planted clique][
  TODO
]

= Quantum Computation

In his seminal 1982 paper @Feynman_1982, Feynman observed that simulating quantum systems on classical computers is inefficient, and proposed the idea of a quantum computer as a more efficient alternative.

It is well known that the state of a quantum system is described by a complex vector in a Hilbert space, and the dimension of this space grows exponentially with the number of particles, or qubits, in the system. But this, by itself, is not unique to the quantum world.
Classical probabilities, after all, can also be described by a state vector in some linear space, where the components are non-negative real numbers. Quantum probability amplitudes, on the other hand, can be negative, or more generally, complex.

= Quantum Average Case Complexity

== Axes of Quantum Average Case Complexity

A classical distributional problem specifies a task and a distribution over instances. To study its complexity we also specify what the solver can do and how it may use a solver for another problem. Each of these choices can be quantized separately:

+ *Sampler ($class.PSamp -> class.BQPSamp$).* Let a polynomial-time quantum computation generate the input distribution $D_n$, but measure its output so the instance is still a classical string $x$. This changes which distributions the model allows, not what the solver receives. In particular, a quantum sampler that outputs a bit string is different from a source that hands the solver a quantum state.
+ *Solver ($class.AvgBPP -> class.AvgBQP$).* Give the heuristic scheme a quantum computer, while keeping the input $x$ and the output in ${0,1,bot}$ classical. On a fixed input, the error and abstention probabilities are now over quantum measurement outcomes. The outer probability in the usefulness condition is still over $x tilde D_n$.
+ *Reduction.* Let a quantum computation transform instances or make oracle calls. There are two distinct choices: a quantum reduction can still ask classical queries and receive classical answers, or it can query a reversible oracle coherently on a superposition of query strings. The latter needs a specified oracle interface and a new account of query domination: measuring the query register to obtain a classical query path can change the computation. A quantum target solver alone does not make a reduction quantum.
+ *Input.* Give the solver an actual $n$-qubit state $rho$, rather than a classical description of the state. The input model must then specify the ensemble of states and the required answer, as well as how many copies the solver receives or whether it can call a preparation circuit. These choices matter: unknown states cannot in general be copied, and nonorthogonal states cannot in general be distinguished perfectly.
+ *Task and output (decision versus search).* A decision problem still asks for a bit; a search problem may ask for a classical witness or require the solver to prepare a quantum state satisfying a verification test. A quantum solver can address either kind of search. Whether search reduces to decision is a separate question, especially when the output is a state rather than a string whose bits can be recovered one at a time.

The next two sections take only the solver to be quantum: instances and answers remain classical, the completeness result uses a classical sampler, and its reduction makes classical randomized queries.

== The Complexity Class $class.AvgBQP$

We quantize only the algorithm in @def:AvgBPP. The input $x$ is still a classical string, and the algorithm returns a classical bit or the failure symbol $bot$.

#definition[The class $class.AvgBQP$][
  A distributional problem $(L, D)$ is in $class.AvgBQP$ if there exists a uniform quantum algorithm $A(x; delta)$ with outputs in ${0, 1, bot}$ such that for every input length $n$ and tolerance $0 < delta <= 1$:
  - (Effectiveness) On every $n$-bit input, $A(x; delta)$ runs in time $"poly"(n/delta)$.
  - (Correctness) For every $x in "Supp"(D_n)$, $Pr_A (A(x; delta) in.not {L(x), bot}) <= 1/4$.
  - (Usefulness) $Pr_(x tilde D_n) (Pr_A (A(x; delta) = bot) >= 1/4) < delta$.

  Here $Pr_A$ is over the outcomes of the quantum computation on a fixed input. Only the outer probability in the usefulness condition is over the draw of $x$ from $D_n$.
]<def:AvgBQP>

The definition does not require an efficient sampler for $D$. In $(class.AvgBQP, class.PSamp)$ we additionally require that $D$ be samplable in classical probabilistic polynomial time.

== A Complete Problem for $class.AvgBQP$ <sec:avgbqp-completeness>

We construct a complete problem for $(class.AvgBQP, class.PSamp)$: quantum circuit acceptance above a supplied threshold, with an artificial but classically samplable distribution. As in Appendix C, the reduction makes two nonadaptive queries and is errorless with an exact oracle. Unlike the construction in Appendix C, the reduction uses classical randomness to choose its thresholds. This lets the sampler avoid executing quantum circuits.

The reduction must also compose with a classical heuristic scheme for the target problem: if $(K, nu)$ is in $(class.AvgBPP, class.PSamp)$, we want every problem in $(class.AvgBQP, class.PSamp)$ to be in $(class.AvgBPP, class.PSamp)$.

We have the following definition of classical, randomized, Turing reductions for distributional problems.

#definition[Randomized, errorless, average-case reduction][
  A distributional problem $(L, D)$ is _randomized, errorless, average-case, Turing reducible_ to $(K, nu)$ if $exists$ a randomized polynomial-time Turing machine $R^K (x; delta; r)$ equipped with an oracle for $K$ and a random tape $r$ such that:
  - (Effectiveness) $R(x; delta; r)$ runs in time bounded by some polynomial in $abs(x)/delta$, irrespective of the coin tosses represented by $r$ or the answers of the oracle.
  - (Correctness) For every $x in "Supp"(D_n)$ and every tape $r$, the exact-oracle computation returns a value in ${L(x), bot}$.
  - (Query support) On each such computation, every query $y$ belongs to $"Supp"(nu_(abs(y)))$. This is required even on exceptional inputs: the target scheme guarantees bounded error only on its support.
  - (Usefulness) $forall n, delta quad exists E_(n, delta) subset {0,1}^n$ such that $D_n (E_(n, delta)) <= delta$ and $forall x in.not E_(n, delta)$ and $forall r$, we have $R^K (x; delta; r) = L(x)$.
  - (Domination) Let $"Ask"_(R^K)(x; delta; r; y)$ be the indicator function for whether $R^K (x; delta; r)$ queries the oracle with input $y$. Then
    $ sum_(x in {0,1}^n \\ E_(n, delta)) D_n (x) EE_r ["Ask"_(R^K)(x; delta; r; y)] <= p(n/delta) nu_(m(n, delta))(y), $
    where $p$ is a polynomial and all queries for source parameters $n,delta$ have the same length $m(n,delta)$, bounded by a polynomial in $n/delta$.

  We write $(L, D) <=_R (K, nu)$ to denote that $(L, D)$ is randomized, errorless, average-case, Turing reducible to $(K, nu)$.
]

Our goal is to show a collapse theorem for $(class.AvgBQP, class.PSamp)$ to $(class.AvgBPP, class.PSamp)$. To do this, we will first need to show that $(class.AvgBPP, class.PSamp)$ is closed under this notion of reduction.
The proof is slightly more involved than the corresponding case for $class.AvgP$ being closed under deterministic, errorless, average-case Turing reductions, since we need to account for two sources of randomness: the reduction's random queries and the $class.AvgBPP$ oracle's random answers.

#theorem[
  If $D in class.PSamp$, $(L, D) <=_R (K, nu)$, and $(K, nu) in (class.AvgBPP, class.PSamp)$, then $(L, D) in (class.AvgBPP, class.PSamp)$.
]

#proof[
  Our goal is to construct a classical, randomized algorithm $A(x; delta)$, running in $"poly"(n/delta)$ such that:
  $
    forall x in "Supp"(D_n), quad Pr_A (A(x; delta) in.not {L(x), bot}) & <= 1/4, \
                     Pr_(x tilde D_n) (Pr_A (A(x; delta) = bot) >= 1/4) & < delta.
  $

  Let $B(y; eta)$ be a $class.AvgBPP$ algorithm for $(K, nu)$. Let $H_m$ be the subset of $"Supp"(nu_m)$ where $Pr_B (B(y; eta) = bot) >= 1/4$. So $nu_m (H_m) < eta$. For every supported $y in.not H_m$, we therefore have $Pr_B (B(y; eta) = K(y)) > 1/2$.

  First, amplify $B$. Choose any fixed rational threshold $1/4 < tau < 1/2$. These endpoints come from the preceding bounds: the wrong bit has probability at most $1/4$ on every supported query, while the correct bit has probability greater than $1/2$ on a good query. Run $B$ independently $s$ times and return the unique bit whose empirical frequency is at least $tau$; if there is no unique such bit, return $bot$. Denote this algorithm by $hat(B)$.

  Write $g = min(tau - 1/4, 1/2 - tau)$. Returning the wrong bit requires an upward deviation of at least $g$. On a good query, failing to return the correct bit requires either that deviation or a downward deviation of at least $g$ for the correct bit. Hoeffding's inequality therefore gives
  $
    Pr(hat(B)(y; eta) = 1 - K(y)) & <= exp(-2s g^2)   && "on every supported query", \
       Pr(hat(B)(y; eta) != K(y)) & <= 2 exp(-2s g^2) && "on every good query".
  $
  The midpoint $tau = 3/8$ maximizes the smaller gap: $g = 1/8$, giving the exponent $-s/32$.

  There are two distinct budgets. First, on a typical input we need the probability of abstention to be below $1/4$. Choose fixed positive rational constants $a,b$ with $a+b <= 1/4$: allow probability $a$ for simulation failures along a good path and $b$ for drawing a tape whose path visits $H_m$. If $q >= 1$ bounds the number of queries, it suffices to make each amplified failure probability at most $alpha = a/q$. Take $s = ceil(ln(2q/a)/(2g^2))$. For example, $a=1/64$ and $tau=3/8$ recover $s=ceil(32 ln(128q))$.

  Second, the exceptional *input mass* must be less than $delta$. Run the reduction at $epsilon=delta/2$, reserving the other half for inputs that too often query $H_m$. Here $q$ is evaluated at $epsilon$, and $P=max(1, p(n/epsilon))$. Domination followed by Markov will charge at most $P eta/b$ input mass for those frequent visits, so choose $eta=b(delta-epsilon)/(2P)$. The extra factor of two just leaves slack for the strict inequality; the same argument works with $epsilon$ any fixed fraction of $delta$ strictly between zero and one.

  We can now define $A(x; delta)$ as running $R(x; epsilon; r)$ with a fresh random tape and replacing each oracle query with an independent execution of $hat(B)(dot, eta)$. If any call returns $bot$, then $A$ returns $bot$. Otherwise, it returns the answer of the reduction.

  Now we show that $A$ is a $class.AvgBPP$ algorithm.

  - (Effectiveness) The running time of $A$ is polynomial in $n/delta$ since the reduction runs in polynomial time and each oracle query is replaced by $s$ executions of $B$, with query length and $1/eta$ polynomially bounded in $n/delta$.
  - (Correctness) Fix a supported input $x$ and a tape $r$. Until an abort or the first wrong oracle answer, the simulation follows the exact-oracle path, whose queries are all supported. Without a wrong answer, $A$ returns either $bot$ or the exact reduction's answer. By a union bound over the at most $q$ queries on that path, and then averaging over $r$, we have
    $ Pr(A(x; delta) in.not {L(x), bot}) <= q alpha = a < 1/4. $
  - (Usefulness) Write $E = E_(n,epsilon)$ and $m = m(n,epsilon)$. Define $h(x) = Pr_r (R^K (x; epsilon; r) "queries at least one member of" H_m)$. Domination gives us:
    $
      sum_(x in.not E) D_n (x) h(x) & <= sum_(y in H_m) sum_(x in.not E) D_n (x) Pr_r ["Ask"_(R^K)(x; epsilon; r; y) = 1] \
                                    & <= P nu_m (H_m) <= P eta.
    $
    By Markov's inequality, inputs outside $E$ with $h(x) >= b$ have total mass at most $P eta/b = (delta-epsilon)/2$. On any other supported input outside $E$, the exact reduction returns $L(x)$ on every tape. With probability $1-h(x)$ its path avoids $H_m$. On each such tape the probability that any simulated answer on that path differs from the exact answer is at most $q alpha$. Hence
    $ Pr_A (A(x; delta) = bot) <= h(x) + q alpha < b + a <= 1/4. $
    The inputs on which abstention can reach $1/4$ therefore have mass at most $D_n(E) + P eta/b <= epsilon + (delta-epsilon)/2 < delta$, as required.

  This proves $(L,D) in class.AvgBPP$, and $D in class.PSamp$ by hypothesis.
]

Consequently, once $(K, nu)$ is shown complete for $(class.AvgBQP, class.PSamp)$ under this reduction, a classical $class.AvgBPP$ scheme for $(K, nu)$ would put every member of $(class.AvgBQP, class.PSamp)$ in $(class.AvgBPP, class.PSamp)$. The reverse inclusion follows by simulating a classical randomized algorithm on a quantum computer.

=== The language and its distribution

#definition[Quantum circuit acceptance above a binary threshold][
  At length $2N$ with $N >= 4$, split the instance into two $N$-bit fields. The first holds a self-delimiting description of a quantum circuit $C$, marked by an initial `1` and padded on the right with zeros. The circuit uses Hadamard, $T$, and CNOT gates, has at most $N$ gates and $N$ qubits, and has a designated output qubit. The second field holds a threshold $t=t_1 dots t_N$ with value $v(t)=sum_(i=1)^N t_i 2^(-i)$.

  Let $p_C$ be the probability of measuring $1$ on the output qubit after running $C$ on the all-zero state. The language $K$ accepts exactly the valid pairs $(C,t)$ with $p_C > v(t)$. This is a total language: no gap is promised, and ties and malformed instances are rejected.
]

The classical sampler in Appendix C estimates a candidate circuit's acceptance probability and filters out circuits too close to a fixed threshold. We cannot use that filter and still claim a classical polynomial-time sampler for quantum circuits. Instead, we choose the threshold independently of the circuit, uniformly from the $N$-bit dyadics in $[5/16, 7/16)$. This interval lies strictly between the source scheme's wrong-bit bound $1/4$ and its good-input correct-bit bound $1/2$.

Define the target sampler $nu$ as follows:

+ At odd lengths or $N<4$, return the all-zero string. Otherwise, with probability $2^(-N)$ return a uniform $2N$-bit string. This branch ensures query support even on exceptional source inputs.
+ Draw $N$ fair bits and try to parse a prefix coding a triple $(G,n,k)$, using the program and integer codes from Appendix C. Run the classical randomized generator $G(n,k)$ with fresh coins for at most $N$ interpreter steps. On timeout, invalid code, or an output that is not a circuit fitting the first field, return the all-zero string.
+ Given a valid circuit, write it in the first field. Set the first four threshold bits to `0101` or `0110` with equal probability, and fill the remaining $N-4$ bits with independent fair bits.

All these steps take classical polynomial time. The last step samples uniformly from the $2^(N-3)$ grid points in the chosen interval. For any fixed circuit and $h>0$, an interval of radius $h$ about $p_C$ contains at most $2h dot 2^N+1$ grid points. This bound applies conditional on any circuit produced in the generator branch, without knowing its acceptance probability. Including the uniform branch and noting that the fallback is malformed, we get
$
  Pr_((C,t) tilde nu_(2N))[(C,t) "is valid and" abs(p_C-v(t)) <= h]
    <= 16h + 9 dot 2^(-N).
$<eq:quantum-threshold-mass>

#theorem[Complete quantum circuit acceptance problem][
  $(K,nu)$ is complete for $(class.AvgBQP, class.PSamp)$ under classical randomized, errorless distributional Turing reductions, even with just two nonadaptive queries.
]

#proof[Membership][
  Reject malformed instances immediately. For tolerance $eta <= 32 dot 2^(-N)$, simulate the circuit exactly and compare $p_C$ with $v(t)$. To see why this is possible in time $2^N "poly"(N)$, let $zeta = exp(i pi/4)$. Each amplitude can be written in the basis $1,zeta,zeta^2,zeta^3$ with dyadic rational coefficients. A Hadamard introduces at most one factor of $2$ into the common denominator, since $1/sqrt(2)=(zeta-zeta^3)/2$; $T$ multiplies selected amplitudes by $zeta$, and CNOT permutes amplitudes. Thus the coefficients have polynomial bit length. Summing the squared magnitudes for the output-$1$ basis states gives $p_C in QQ(sqrt(2))$. Comparing this value with a dyadic threshold reduces to deciding the sign of $a+b sqrt(2)$ for rational $a,b$, exactly by comparing signs and, when the terms have opposite signs, squared magnitudes. In this branch $2^N <= 32/eta$, so the running time is polynomial in $N/eta$.

  Otherwise, set $h=eta/128$. Estimate $p_C$ by the accepting fraction from $O(h^(-2))$ independent runs of $C$ on fresh all-zero states. By Hoeffding, the estimate differs from $p_C$ by at most $h$ with probability at least $15/16$. Return the bit given by the sign of the estimated difference from $v(t)$ only when its magnitude exceeds $h$; otherwise return $bot$. A wrong bit requires a failed estimate. When the true gap is greater than $2h$, abstention also requires a failed estimate. By @eq:quantum-threshold-mass, the mass of valid instances with gap at most $2h$ is bounded by
  $ 32h + 9 dot 2^(-N) < eta/4 + 9 eta/32 < eta. $
  This proves correctness, usefulness, and polynomial running time. The sampler is in $class.PSamp$ by construction.
]

#proof[Hardness][
  Fix $(L,D)$ with a $class.AvgBQP$ scheme $A$ and a classical sampler $S$ for $D$. Given $x$ of length $n$ and tolerance $delta$, set $k=ceil(log_2(1/delta))$ and $epsilon=2^(-k)$, so $delta/2 < epsilon <= delta$. For each $b in {0,1}$, construct a circuit $C_b(x)$ that tests whether $A(x;epsilon)$ outputs $b$. By classical uniformity, this only requires writing down the circuit, not running it. Hardwire $x$ and $epsilon$ and compute the output-bit predicate reversibly. If needed, defer intermediate measurements using ancillas and reversible classical control, and compile to the fixed gate set with total acceptance-probability error at most $1/32$; standard gate synthesis achieves this in polynomial time by approximating each gate to inverse-polynomial accuracy.

  *Padding.* Let $G$ be the fixed classical program that samples $x$ with $S(1^n)$, chooses a fair bit $b$, and writes the unpadded description of $C_b(x)$. Choose a common $N >= max(4,n,k)$, polynomially bounded in $n+2^k$, large enough for the generator's worst-case running time, both circuit fields, and the triple's prefix code. Both queries therefore have length $2N$, and the reduction runs in classical polynomial time in $n/delta$.

  *Correctness and usefulness.* Independently for each query, choose a threshold from the sampler's grid. Ask both queries and return the unique bit whose query is accepted, or $bot$ if there is no unique such bit. On every supported input, the wrong-bit circuit has acceptance probability at most $1/4+1/32=9/32<5/16$, so it is rejected for every tape. Let $E$ contain the unsupported inputs and the inputs on which $A(x;epsilon)$ abstains with probability at least $1/4$. Then $D_n(E)<epsilon<=delta$. Outside $E$, the correct-bit circuit has acceptance probability greater than $1/2-1/32=15/32>7/16$, so it is accepted for every tape. The second query matters because a rejection of $C_1(x)$ alone need not be evidence for $0$: the source scheme might mostly abstain. The uniform branch of $nu$ gives both queries support even on exceptional inputs.

  *Domination.* Write $Q_b(x)$ for the random query using $C_b(x)$ and let $lambda$ be the prefix weight of $(G,n,k)$. The generator branch has probability at least $1/2$, and conditional on selecting the triple the sampler chooses either bit with probability $1/2$. The threshold distribution in this branch is exactly the reduction's distribution for each query. Hence for every $2N$-bit string $y$,
  $
    nu_(2N)(y) >= lambda/4 sum_(x in.not E) D_n(x) sum_(b in {0,1}) Pr[Q_b(x)=y].
  $
  By the union bound the inner sum is at least the probability that the reduction asks $y$. For fixed $G$ the triple's code length is $O_G(1)+O(log(N+2))$, so the domination factor $4/lambda$ is polynomial in $n/delta$.
]

The padding, universal mixture, and two-query argument are the same as in Appendix C. The new ingredient is the random threshold: it bounds the mass of small gaps without a quantum filter, and drawing thresholds from the same grid gives domination. The closure proof above now gives the desired collapse if $(K,nu)$ has a classical $class.AvgBPP$ scheme. The same closure proof works with an $class.AvgBQP$ target scheme, since independent quantum runs give independent classical outputs and the rest of the simulation uses classical control.

= Examples of Quantum Average Case Complexity

== Random Hamiltonian Simulation

== Quantum XOR Games

#pagebreak()
#show heading.where(level: 1): it => it.body;
= Appendix A. Probability Theory

== Markov's Inequality

TODO

#theorem[Markov's inequality][
  Let $X$ be a non-negative random variable. Then for any $a > 0$,
  $ Pr(X >= a) <= EE(X)/a. $
]<thm:Markov-inequality>

== Hoeffding's Inequality

#theorem[Hoeffding's inequality for Bernoulli variables][
  Let $X_1, ..., X_n$ be independent random variables such that $0 <= X_1 <= 1$. Consider the sum of these random variables,
  $ S_n = X_1 + ... + X_n. $
  Then we have for all $epsilon > 0$,
  $
         Pr(S_n - EE(S_n) >= epsilon) & <= exp((-2 epsilon^2)/n), \
    Pr(abs(S_n - EE(S_n)) >= epsilon) & <= 2 exp((-2 epsilon^2)/n).
  $
  Or equivalently,
  $
       Pr((S_n - EE(S_n))/n >= epsilon) & <= exp(-2 n epsilon^2), \
    Pr(abs(S_n - EE(S_n))/n >= epsilon) & <= 2 exp(-2 n epsilon^2).
  $
]<thm:Hoeffding-inequality>

#proof[
  TODO
]

= Appendix B. Levin's universal search

Given some relation $V subset.eq X times Y$, there is some assosciated search problem: given $x in X$, find any $y in Y$ such that $V(x, y) = 1$.

#definition[Verifiable search problem][
  Fix a deterministic verifier $V(x,y)$. On input $x$, the task is to return any witness $y$ for which $V(x,y)=1$, if one exists. For SAT, $y$ is a truth assignment and $V$ evaluates the given formula $x$ on that assignment.
]

If this search problem is computable, i.e. if there exists some algorithm $p$ that finds a solution for every $x$ in the domain, then there is an algorithm that finds a solution for every $x$ in asymptotically optimal time. This is _Levin's universal search_ @Levin_1973.

Fix a universal interpreter and a prefix-free program encoding. Give program $p$ weight $w_p=2^(-abs(p))$, where $abs(p)$ is its encoded length. Prefix-freeness ensures that the weights sum to at most one.
#footnote[This is Kraft's inequality, whichs states that a binary language with codewords lengths $l_1, l_2, ... l_m$, there exists a prefix-free code with these lengths if and only if $sum_(i=0)^m 2^(-l_i) <= 1$.]
We can therefore treat each weight as a share of one time budget.

#algorithm[Levin's universal search][
  - On input $x$, run phases $i=0,1,2,dots$ until a witness is found. In phase $i$:
    - Set the budget $B=2^i$. List the programs $p$ with $abs(p) <= i$.
    - For each such $p$, run $p(x)$ with $floor(B w_p)$ steps. If it returns a candidate $y$, use the remainder of *that same allocation* to check $V(x,y)$.
    - If the check accepts, return $y$ and stop. Otherwise, including when the allocation expires, continue the schedule.
]

We measure simulation and verification in the fixed interpreter.
Use an encoding whose eligible programs can be listed in $O(B)$ time per phase. For example, prefix a binary program body of length $k$ by $k$ ones and a zero. The resulting length is $2k+1$, so at budget $2^i$ we need only enumerate bodies of length at most $(i-1)/2$.

== Properties of universal search

#theorem[Instance-wise search bound][
  If there exists some program $p$ that produces a valid witness $y$ for $x$, and $T_p (x)$ is the time to produce *and verify* it, then universal search returns a valid witness within time
  $ T_("search")(x) = O(2^(abs(p)) T_p (x)). $
]

#proof[
  For the time allocation to be sufficient, we need $B w_p >= T_p (x)$ or equivalently, $B >= (T_p (x))/w_p$.
  Each phase costs $O(B)$: listing programs fits in this bound, and each individual time allocation sums to at most $B$. Since the budget doubles each round, all earlier budgets together sum to less than the last.
  So the total time is $O(B)$ which is $O(T_p (x)/w_p) = O(2^abs(p) T_p (x))$, as claimed.
]

#remark[
  - *Optimality for each input.* The bound holds for every successful program on this particular $x$, without knowing which program is fastest. For a fixed polynomial-time witness finder with polynomial-time checking, the overhead is a constant factor independent of $x$.
  - *No false witnesses, but no certificate of failure.* Only verified witnesses are returned. If a witness exists, even a program that just prints it eventually gets enough time. If none exists, the search runs forever: a long wait does not certify unsatisfiability.
  - *Dependence on the encoding.* Each extra program bit halves its time share. The factor can be enormous, and the guarantee does not turn an exponential-time solver into a polynomial-time one.
]

== Distributional universal search

In the original universal search problem, we are given some predicate $V subset.eq X times Y$, a particular input $x in X$, and asked to find some $y in Y$ such that $V(x, y) = 1$. A natural extension of this is to generalise $V$ to a distribution $D$ over $X times Y$. Now, given some input $x in X$, the task is to sample from the conditional distribution $D_x$ for $y$.

Unfortunately, even if $D$ is polynomial-time samplable, there is no guarantee that $D_x$ is polynomial-time samplable.
Furthermore, for search, $V(x,y)$ is a property of a specific input $x$ and it's witness $y$. For distributional search, whether the $y$ sampled is valid or not is not a property of $x$ and $y$ alone, but of the entire distribution. This makes it difficult to verify whether a sampled $y$ is valid or not. So this naive generalisation of universal search is not very useful.

== Finding witnesses vs. dominating distributions

There is another way to generalise search. Rather than ask for the *same law* as an unknown generator, ask for a single sampler that does not make any generator's outputs *too rare*. For example, one solver might always return the first satisfying assignment of a formula, and another the last. No sampler can have both of these laws when the assignments differ. It can, however, give each solver a share of its trials. This is enough if our goal is to *find* an assignment with a given property, rather than to reproduce a specified distribution.

#definition[Clocked universal mixture][
  Fix an input $x$ and a budget $B$. Draw $B$ fair bits and read a prefix-free program code from their prefix, if one is present. If the selected program is $G$, run $G(x)$ with fresh coins for at most $B$ interpreter steps. Return its output, or a distinguished failure symbol on timeout, missing code, or invalid output. An optional common filter may reject an output, in which case also return failure.
]

#lemma[Every event inherits its generator's share][
  Fix a generator $G$ with $abs(G) <= B$ and an event $F$ not containing failure. Let $p$ be the probability that $G(x)$ finishes within the clock and produces an output in $F$. If the filter retains such outputs with conditional probability at least $c$, the universal trial returns an element of $F$ with probability at least
  $ 2^(-abs(G)) p c. $
  Without a filter take $c=1$. The bound holds for *every* event, although the universal sampler is not told which event will matter.
]

#proof[
  The prefix selects $G$ with probability $w_G=2^(-abs(G))$. Conditional on that choice, the fresh coins give exactly the clocked execution of $G(x)$. Multiplying the probabilities of selection, production, and retention gives $w_G p c$ from this branch alone. Outputs from other branches can only help.
]

#remark[The search interpretation][
  Suppose $F$ is recognizable, $p>0$, and there is no filter. Repeat independent universal trials until an output belongs to $F$. A generator that we knew to use would need $1/p$ trials on average; the universal sampler needs at most $1/(w_G p)$. If one trial, including recognition, costs at most $T$, the corresponding universal expected-time bound is $T/(w_G p)$. Thus the description-length penalty has an operational meaning: *not knowing the generator costs a factor of at most $2^(abs(G))$ in the number of attempts*. When a deterministic solver always finds a witness within the clock, $p=1$, and we recover the same factor as in Levin search. The schedules are different: Levin's search guarantees success by a deadline without knowing the solver's time, whereas repeated sampling gives an expected bound at a chosen clock.
]

== Why this gives domination in Appendix C

In the completeness proof, we want one target distribution before we know which source problem will be reduced to it. The useful generator is the one that samples a source input and compiles it into an oracle query. The event of interest can be as small as $F={y}$ for a *particular* query $y$. The mixture lemma says that a generator's query probability is preserved up to its selection weight and the filter's retention probability. This is stronger than merely saying the query is in the target's support: it bounds how many independent trials one would need to see it.

Concretely, let $E$ be the exceptional source inputs in Appendix C and let $Q_0,Q_1$ be the deterministic reduction's two queries. The selected triple $(G,n,k)$ samples $x$ from $D_n$ and chooses one of the two queries by a fair coin. Its probability of producing a query in $F$ *from outside* $E$ is therefore
$ p_F = 1/2 sum_(b in {0,1}) Pr_(x tilde D_n)[x in.not E " and " Q_b(x) in F]. $
Padding makes the clock sufficient. The generator branch has probability at least $1/2$, the triple has prefix weight $lambda$, and the filter retains each of these good-source queries with probability at least $1/2$. Keeping just this contribution gives $nu_(2N)(F) >= lambda p_F/4$. Taking $F={y}$ and using a union bound on the two queries gives precisely the domination factor $8/lambda$ of Appendix C. For fixed $G$, specifying $n,k <= N$ adds only $O(log N)$ bits, so this factor is polynomial rather than exponential in the query length.

The common principle is that we can reserve a share for a useful program *before we know its identity*. Levin reserves a share of computation steps; the universal distribution reserves a share of independent trials.#footnote[Hutter's proof-guided search (@Hutter_2002, §§4–5) pays for description length differently. It enumerates candidate proofs in order of length, rather than giving each proof length an equal share of time. Discovering a length-$L$ proof of correctness and a time bound costs at most $O(2^L L^2)$ with Hutter's checker. This is an additive delay: once the proof is found and the certified bound evaluated, the program can receive the full execution share for a round if its bound is the smallest known. Prefix weights still govern the separate task of evaluating candidate time bounds, but proof length does not permanently throttle execution as program length does in Levin search.] Neither promise requires identifying the fastest solver or certifying that a generator has the desired law.

= Appendix C. A complete circuit acceptance problem for $class.AvgBPP$

A Boolean circuit with fair random input bits is a bounded randomized computation. Asking whether its acceptance probability exceeds a supplied threshold therefore gives a circuit analogue of bounded halting. Here we prove completeness under the *deterministic* errorless distributional Turing reduction of @def:deterministic-turing-reduction-avgP. The reduction asks two fixed-threshold queries. As in the earlier bounded-machine construction, it is the classical sampler, not the reduction, that tests candidate instances.

== The language and its distribution

At length $2N$, split the instance into two $N$-bit fields. The first contains a self-delimiting description of a single-output Boolean circuit $C$, marked by an initial `1` and padded on the right with zeros. An all-zero field is therefore invalid. Allow at most $N$ input wires and $N$ gates. The second field is a threshold $t$ with binary value $v(t)=sum_(i=1)^N t_i 2^(-i)$. For a circuit with $d$ input wires, put
$ p_C = 2^(-d) abs({r in {0,1}^d : C(r)=1}). $
The language $K_("cl")$ accepts exactly the valid pairs with $p_C > v(t)$. Ties and malformed instances (including odd lengths) are rejected.

The reduction will always use the threshold $3/8$, halfway between the source scheme's wrong-bit bound $1/4$ and its good-input correct-bit bound $1/2$. Thus we want the sampler to give weight to this particular threshold, but not to concentrate on circuits whose acceptance probabilities are nearly $3/8$. Define $nu$ as follows:

+ At odd lengths or $N<3$, output the all-zero string. Otherwise, with probability $2^(-N)$ output a uniform $2N$-bit string and stop. This small branch ensures full query support even on exceptional source inputs.
+ Draw $N$ fair bits and try to read a prefix coding a triple $(G,n,k)$: a classical randomized program and two nonnegative integers. Use a fixed prefix-free program code and self-delimiting binary integer codes of length $O(log(u+2))$ for integer $u$. Ignore unused suffix bits. Run $G(n,k)$ with fresh coins for at most $N$ steps to generate a circuit. On timeout, invalid code, or a circuit that does not fit, output the all-zero string.
+ *Filter the circuit.* Estimate $p_C$ by the fraction $hat(p)$ of accepting trials on fresh independent assignments. Use $s=ceil(512(N+1) ln 2)$ trials, so by @thm:Hoeffding-inequality the probability that $abs(hat(p)-p_C) >= 1/32$ is at most $2^(-N)$. If $abs(hat(p)-3/8) >= 3/32$, output the padded circuit with threshold `011` followed by zeros. Otherwise output the all-zero string.

The clock and trial count make this a polynomial-time sampler. Two consequences of the filter will be used below. A circuit within $1/16$ of $3/8$ passes with probability at most $2^(-N)$; one at distance at least $1/8$ passes with probability at least $1-2^(-N)$. In each case, violating the intended outcome requires an estimation error of at least $1/32$. Also, if the triple has code length $ell <= N$, its selection probability in the generator branch is $lambda=2^(-ell)$. For fixed $G$ and $n,k <= N$, $ell = O_G(1) + O(log(N+2))$, so $1/lambda$ is polynomial in $N$.

#theorem[
  $(K_("cl"),nu)$ is complete for $(class.AvgBPP,class.PSamp)$ under deterministic errorless distributional Turing reductions, even with just two nonadaptive queries.
]

#proof[Membership][
  Reject malformed instances immediately. At tolerance $eta <= 2 dot 2^(-N)$, compare the number of accepting assignments with the threshold exactly: $2^d <= 2^N <= 2/eta$, so enumeration takes polynomial time in $N/eta$.

  Otherwise, use a constant number of independent trials sufficient by Hoeffding to estimate $p_C$ to within $1/32$ with failure probability at most $1/16$. Return the sign of the comparison with $v(t)$, interpreted as a bit, only if the estimate differs from $v(t)$ by more than $1/32$; otherwise abstain. On every instance a wrong bit requires a failed estimate. On every valid instance with $abs(p_C-v(t))>1/16$, abstention also requires a failed estimate.

  The mass of valid instances within $1/16$ of their threshold is at most $2 dot 2^(-N)$: the uniform branch contributes at most its entire mass $2^(-N)$, and in the generator branch every such candidate survives the filter with probability at most $2^(-N)$. The fallback string is malformed and is never a cause of abstention. Thus the exceptional mass is strictly less than $eta$ in this branch. This proves correctness, usefulness, and polynomial running time.
]

#proof[Hardness][
  Fix a source problem $(L,D)$, its $class.AvgBPP$ scheme $A$, and its classical sampler $S$. On input $x$ of length $n$ and tolerance $delta$, set $k=ceil(log_2(1/delta))$ and $epsilon=2^(-k)$, so $delta/2 < epsilon <= delta$. For each $b in {0,1}$, construct a circuit $C_b (x)$ with random input wires $r$ whose output is $1$ exactly when $A(x;epsilon;r)=b$. This is a uniform polynomial-time construction: unroll the clocked computation of $A$ into a Boolean circuit, hardwire $x$ and $epsilon$, and leave its random tape as input wires.

  Choose a common padding size $N$ as below and use the fixed threshold $v(t)=3/8$ in both queries $Q_b(x)=(C_b (x),t)$. Return the bit whose query is accepted if there is exactly one; otherwise abstain. On any supported input the wrong bit has probability at most $1/4$, so its query is always rejected. Let $E$ consist of inputs on which $A(x;epsilon)$ abstains with probability at least $1/4$, together with the unsupported inputs. Its mass is less than $epsilon <= delta$. Outside $E$ the correct bit has probability greater than $1/2$, so its query is accepted. Crucially, on these inputs *both* query circuits are at distance at least $1/8$ from the threshold: the wrong one below it, the correct one above it.

  *Padding.* Take the fixed generator $G$ that samples $x$ using $S(1^n)$, chooses a fair bit $b$, and outputs the unpadded circuit $C_b (x)$ using the reduction's compiler. Choose $N >= max(3, n, k)$ as a computable polynomial bound in $n+2^k$ large enough for this generator's worst-case running time, the circuit fields, and the triple's prefix code. Thus $N$ depends only on $n,k$, both queries have length $2N$, and constructing them takes deterministic polynomial time in $n/delta$. The reduction only writes down descriptions; it never samples $x$, $b$, or a circuit assignment.

  *Domination.* In the target sampler, the generator branch has probability at least $1/2$, the desired triple is selected with probability $lambda$ in that branch, and either bit is chosen with probability $1/2$. For $x$ outside $E$ either query passes the filter with probability at least $1/2$. Hence for every query string $y$ of length $2N$,
  $ nu_(2N)(y) >= lambda/8 sum_(x in.not E) D_n(x) sum_(b in {0,1}) bold(1)[Q_b (x)=y]. $
  The inner sum is at least the indicator that the reduction asks $y$, even when the queries coincide. Rearranging proves domination with factor $8/lambda$, polynomial in $n/delta$. The exceptional inputs need not pass the filter often: their queries still have support by the uniform branch, and domination is required only outside $E$.
]

#let bib = ```bib
 @article{Hutter_2002, author={Hutter, Marcus}, title={The Fastest and Shortest Algorithm for All Well-Defined Problems}, journal={International Journal of Foundations of Computer Science}, volume={13}, number={3}, pages={431–443}, year={2002}, url={https://arxiv.org/abs/cs/0206022} }

 @article{Levin_1973, author={Levin, Leonid A.}, title={Universal Sequential Search Problems}, journal={Problems of Information Transmission}, year={1973}, volume={9}, number={3}, pages={265–266}, url={https://www.mathnet.ru/eng/ppi914} }

 @book{Arora_Barak_2009, title={Computational Complexity}, author={Arora, Sanjeev and Barak, Boaz}, language={en}, year={2009}, isbn={9780521424264} }

 @article{Bogdanov_Trevisan_2021, title={Average-Case Complexity}, url={http://arxiv.org/abs/cs/0606037}, DOI={10.48550/arXiv.cs/0606037}, note={arXiv:cs/0606037}, number={arXiv:cs/0606037}, publisher={arXiv}, author={Bogdanov, Andrej and Trevisan, Luca}, year={2021}, month=aug, language={en} }

 @article{Itsykson_2010, title={Structural complexity of AvgBPP}, volume={162}, ISSN={0168-0072}, DOI={10.1016/j.apal.2010.09.006}, number={3}, journal={Annals of Pure and Applied Logic}, author={Itsykson, Dmitry}, year={2010}, month=dec, pages={213–223} }

 @article{Feynman_1982, title={Simulating physics with computers}, volume={21}, ISSN={1572-9575}, DOI={10.1007/BF02650179}, number={6}, journal={International Journal of Theoretical Physics}, author={Feynman, Richard P.}, year={1982}, month=jun, pages={467–488}, language={en} }

 @book{Roughgarden_2021, address={Cambridge}, title={Beyond the Worst-Case Analysis of Algorithms}, ISBN={978-1-108-49431-1}, url={https://www.cambridge.org/core/books/beyond-the-worstcase-analysis-of-algorithms/8A8128BBF7FC2857471E9CA52E69AC21}, DOI={10.1017/9781108637435}, publisher={Cambridge University Press}, year={2021} }
```

#bibliography(bytes(bib.text), full: true, style: "ieee")
