
PY := python3

FONT_DIR ?= $(patsubst %/,%,$(dir $(shell kpsewhich texgyretermes-regular.otf)))
ifneq ($(FONT_DIR),)
export FONT_DIR
endif

FIG_W       ?= 3.22        # just inside a usenix2019_v3 column; the pair fits the 7in width
ROW_IN      ?= 1.35        # height of the throughput row, matched by the latency row
TPUT_YTICKS ?= 200,400,800
TPUT_YMAX   ?= 800
TPUT_LOG    ?= 1           # log throughput axis, so panels carry measured kops/s unscaled
SHOW_WRITE  ?= 0
BASELINE_SAME_TESTBED ?= aqueduct
BASELINE_AXES         ?=
XLIM  ?= 0,110
XTICK ?= 0,30,60,100

SYSTEMS_955      ?= aqueduct aqueduct_ft rocksteady
SYSTEMS_5050     ?= aqueduct aqueduct_ft rocksteady
LEGEND_955       ?= 0
LEGEND_5050      ?= 0
MIG_WINDOWS_955  ?= rocksteady:20-102,ramcloud:20-102,fulva:20-102,memelastic:20-102
MIG_WINDOWS_5050 ?= rocksteady:20-102,ramcloud:20-102,fulva:20-102,memelastic:20-102
NODATA_5050      ?= 1

.PHONY: all force clean norepl wl5050 legend

PAPER_FIGS := figures/ablation_955.pdf figures/ablation_5050.pdf figures/ablation_legend.pdf \
              figures/sota_ft.pdf figures/sota_rs.pdf figures/sota_legend.pdf

# Guard, matching experiments/crash_recovery and experiments/replica_count: the raw
# logs under data/ are not in git, so in a plain clone there is nothing to redraw and
# the committed PDFs under figures/ are what the paper uses. Without this, `make
# figures` (and therefore every latexmk run, via .latexmkrc) stops with
# "No rule to make target 'data/955/aqueduct_ft.csv'".
ifeq ($(wildcard data/955),)
all:
	@echo experiments/baselines: no data/, keeping the committed PDFs
else

all: $(PAPER_FIGS)

figures/baselines.pdf: scripts/plot_baselines.py $(wildcard data/955/*.csv)
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_955)" WORKLOAD=955 FIG_W=$(FIG_W) ROW_IN=$(ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(XTICK) TPUT_YTICKS=$(TPUT_YTICKS) TPUT_YMAX=$(TPUT_YMAX) SHOW_TAIL=1 FRAME=1 \
	    LEGEND=$(LEGEND_955) SHOW_WRITE=$(SHOW_WRITE) \
	    MIG_WINDOWS="$(MIG_WINDOWS_955)" \
	    BASELINE_SAME_TESTBED="$(BASELINE_SAME_TESTBED)" \
	    BASELINE_AXES="$(BASELINE_AXES)" TPUT_LOG=$(TPUT_LOG) \
	    $(PY) scripts/plot_baselines.py data $@

wl5050: figures/baselines_5050.pdf

figures/baselines_5050.pdf: scripts/plot_baselines.py $(wildcard data/5050/*.csv)
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_5050)" WORKLOAD=5050 FIG_W=$(FIG_W) ROW_IN=$(ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(XTICK) TPUT_YTICKS=$(TPUT_YTICKS) TPUT_YMAX=$(TPUT_YMAX) SHOW_TAIL=1 FRAME=1 \
	    LEGEND=$(LEGEND_5050) \
	    MIG_WINDOWS="$(MIG_WINDOWS_5050)" NODATA=$(NODATA_5050) \
	    SHOW_WRITE=$(SHOW_WRITE) \
	    BASELINE_SAME_TESTBED="$(BASELINE_SAME_TESTBED)" \
	    BASELINE_AXES="$(BASELINE_AXES)" TPUT_LOG=$(TPUT_LOG) \
	    $(PY) scripts/plot_baselines.py data $@

legend: figures/baselines_legend.pdf

figures/baselines_legend.pdf: scripts/plot_baselines.py data/955/aqueduct_ft.csv
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_955)" WORKLOAD=955 FIG_W=6.6 ROW_IN=$(ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(XTICK) TPUT_YTICKS=$(TPUT_YTICKS) TPUT_YMAX=$(TPUT_YMAX) SHOW_TAIL=1 \
	    LEGEND=only LEG_NCOL=6 SHOW_WRITE=$(SHOW_WRITE) \
	    NODATA=0 \
	    $(PY) scripts/plot_baselines.py data $@

# --- the split of the old three-system figure --------------------------------
# baselines*.pdf put AnoSys, AnoSysFt and Rocksteady in one row. The ablation (what
# fault tolerance costs) and the comparison with the state of the art are two different
# arguments in two different subsections, so each gets its own figure.
SPLIT_ROW_IN ?= 1.00      # tall enough for the axis titles below, no taller
# "YCSB th/put" is 40pt of rotated text and does not fit a row this short. "Th/put" does.
YLABS         = YLAB_TPUT="Th/put\n(kops/s)" YLAB_LAT="Latency\n(ms)"
SPLIT_FIG_W  ?= 3.21      # same total width as the ablation figure, so the two line up
GRAY_LAT      ?= \#4d4d4d   # grayscale figures: the latency lines are grey, not blue
SOTA_LAT_YLIM ?= 0.01,120  # our p99.9 reaches 55ms, Rocksteady median is 0.02ms
ABL_FIG_W    ?= 1.50      # the ablation is a single-column figure, two panels side by side
# Both arms sit in one panel, so the throughput axis is linear and stops just above them:
# on the log axis the two curves, 10% apart, lie on top of each other.
ABL_YTICKS   ?= 200,400
ABL_YMAX     ?= 520
ABL_XTICK    ?= 0,50,100
ABL_ROW_IN   ?= 1.00      # tall enough for the axis titles, no taller
SYSTEMS_ABL  ?= aqueduct aqueduct_ft
SYSTEMS_SOTA ?= aqueduct_ft rocksteady

SPLIT_FIGS := figures/ablation_955.pdf figures/ablation_5050.pdf \
              figures/ablation_legend.pdf \
              figures/sota_ft.pdf figures/sota_rs.pdf figures/sota_legend.pdf

split: $(SPLIT_FIGS)

# One system, one workload: the SOTA figure is built from four of these, clustered by
# system in LaTeX (AnoSysFt above, Rocksteady below), two workloads per cluster.
# The SOTA figure is built exactly like the ablation one: one image per column, the same
# FIG_W and ROW_IN, so the two figures are the same size down to the point.
define PLOT_SOTA_ONE
	@mkdir -p figures
	SYSTEMS="$(1)" WORKLOAD=$(3) FIG_W=$(ABL_FIG_W) ROW_IN=$(ABL_ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(ABL_XTICK) TPUT_YTICKS=200,800 TPUT_YMAX=800 \
	    PANEL_TITLE=none SHOW_TAIL=1 FRAME=1 LEGEND=0 SHOW_WRITE=$(SHOW_WRITE) \
	    READ_COLOR=$(GRAY_LAT) TAIL_COLOR=$(GRAY_LAT) \
	    $(YLABS) LAT_YLIM=$(SOTA_LAT_YLIM) \
	    MIG_WINDOWS="$(MIG_WINDOWS_955)" NODATA=1 \
	    BASELINE_SAME_TESTBED="$(BASELINE_SAME_TESTBED)" \
	    BASELINE_AXES="$(BASELINE_AXES)" TPUT_LOG=$(TPUT_LOG) \
	    $(PY) scripts/plot_baselines.py data $(2)
endef

figures/sota_ft.pdf: scripts/plot_baselines.py $(wildcard data/955/*.csv)
	$(call PLOT_SOTA_ONE,aqueduct_ft,$@,955)

figures/sota_rs.pdf: scripts/plot_baselines.py $(wildcard data/955/*.csv)
	$(call PLOT_SOTA_ONE,rocksteady,$@,955)

figures/sota_ft_a.pdf: scripts/plot_baselines.py $(wildcard data/5050/*.csv)
	$(call PLOT_SOTA_ONE,aqueduct_ft,$@,5050)

figures/sota_rs_a.pdf: scripts/plot_baselines.py $(wildcard data/5050/*.csv)
	$(call PLOT_SOTA_ONE,rocksteady,$@,5050)

define PLOT_CLUSTER
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_SOTA)" WORKLOAD=$(1) FIG_W=$(SPLIT_FIG_W) ROW_IN=$(SPLIT_ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(ABL_XTICK) TPUT_YTICKS=200,800 TPUT_YMAX=$(TPUT_YMAX) \
	    SHOW_TAIL=1 FRAME=1 LEGEND=0 SHOW_WRITE=$(SHOW_WRITE) $(YLABS) \
	    LAT_YLIM=$(SOTA_LAT_YLIM) \
	    MIG_WINDOWS="$(MIG_WINDOWS_955)" NODATA=$(2) \
	    BASELINE_SAME_TESTBED="$(BASELINE_SAME_TESTBED)" \
	    BASELINE_AXES="$(BASELINE_AXES)" TPUT_LOG=$(TPUT_LOG) \
	    $(PY) scripts/plot_baselines.py data $(3)
endef

define PLOT_OVERLAY
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_ABL)" WORKLOAD=$(1) FIG_W=$(ABL_FIG_W) ROW_IN=$(ABL_ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(ABL_XTICK) TPUT_YTICKS=$(ABL_YTICKS) TPUT_YMAX=$(ABL_YMAX) \
	    OVERLAY=1 SHOW_TAIL=1 FRAME=1 LEGEND=0 SHOW_WRITE=$(SHOW_WRITE) $(YLABS) \
	    MIG_WINDOWS="$(MIG_WINDOWS_955)" NODATA=$(2) \
	    BASELINE_SAME_TESTBED="$(BASELINE_SAME_TESTBED)" \
	    BASELINE_AXES="$(BASELINE_AXES)" TPUT_LOG=0 \
	    $(PY) scripts/plot_baselines.py data $(3)
endef

figures/ablation_955.pdf: scripts/plot_baselines.py $(wildcard data/955/*.csv)
	$(call PLOT_OVERLAY,955,1,$@)

figures/ablation_5050.pdf: scripts/plot_baselines.py $(wildcard data/5050/*.csv)
	$(call PLOT_OVERLAY,5050,$(NODATA_5050),$@)

figures/sota_955.pdf: scripts/plot_baselines.py $(wildcard data/955/*.csv)
	$(call PLOT_CLUSTER,955,1,$@)

figures/sota_5050.pdf: scripts/plot_baselines.py $(wildcard data/5050/*.csv)
	$(call PLOT_CLUSTER,5050,$(NODATA_5050),$@)

figures/ablation_legend.pdf: scripts/plot_baselines.py data/955/aqueduct_ft.csv
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_ABL)" WORKLOAD=955 FIG_W=3.3 ROW_IN=$(ROW_IN) \
	    XLIM=$(XLIM) XTICK=$(XTICK) TPUT_YTICKS=$(TPUT_YTICKS) TPUT_YMAX=$(TPUT_YMAX) \
	    OVERLAY=1 SHOW_TAIL=1 LEGEND=only LEG_NCOL=3 SHOW_WRITE=$(SHOW_WRITE) NODATA=0 \
	    $(PY) scripts/plot_baselines.py data $@

figures/sota_legend.pdf: scripts/plot_baselines.py data/955/aqueduct_ft.csv
	@mkdir -p figures
	SYSTEMS="$(SYSTEMS_SOTA)" WORKLOAD=955 FIG_W=3.3 ROW_IN=$(ROW_IN) \
	    READ_COLOR=$(GRAY_LAT) TAIL_COLOR=$(GRAY_LAT) \
	    XLIM=$(XLIM) XTICK=$(XTICK) TPUT_YTICKS=$(TPUT_YTICKS) TPUT_YMAX=$(TPUT_YMAX) \
	    SHOW_TAIL=1 LEGEND=only LEG_NCOL=4 SHOW_WRITE=$(SHOW_WRITE) NODATA=0 \
	    $(PY) scripts/plot_baselines.py data $@

norepl: figures/norepl_vs_3rep.pdf

figures/norepl_vs_3rep.pdf: scripts/plot_norepl_vs_3rep.py \
        data/5050/aqueduct.csv data/5050/aqueduct_ft.csv
	@mkdir -p figures
	FIG_W=$(FIG_W) $(PY) scripts/plot_norepl_vs_3rep.py data $@

endif

force:
	@rm -f $(PAPER_FIGS)
	@$(MAKE) all

clean:
	rm -f $(PAPER_FIGS) figures/norepl_vs_3rep.pdf
