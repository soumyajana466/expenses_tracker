import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["canvas"];
  static values = {
    type: String,
    data: Object,
    options: Object,
  };

  connect() {
    console.log("Charts controller connected!");
    console.log("Chart type:", this.typeValue);
    console.log("Chart data value:", this.dataValue);

    // Wait for Chart.js to be available and DOM to be ready
    this.waitForChart();
  }

  waitForChart() {
    if (window.Chart && this.canvasTarget) {
      console.log("Chart.js is available and canvas is ready, creating chart");
      this.initializeChart();
    } else {
      console.log("Waiting for Chart.js to load or canvas to be ready...");
      setTimeout(() => this.waitForChart(), 100);
    }
  }

  disconnect() {
    if (this.chart) {
      this.chart.destroy();
    }
  }

  initializeChart() {
    try {
      if (!this.canvasTarget) {
        console.error("Canvas target not found");
        return;
      }

      const ctx = this.canvasTarget.getContext("2d");

      const defaultOptions = {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: "top",
          },
        },
      };

      console.log("Creating chart with data:", this.dataValue);
      console.log("Chart type:", this.typeValue);

      // Ensure data is properly formatted
      let chartData = this.dataValue;
      if (typeof chartData === "string") {
        try {
          chartData = JSON.parse(chartData);
        } catch (e) {
          console.error("Failed to parse chart data:", e);
          this.showError("Invalid chart data format");
          return;
        }
      }

      // Validate chart data structure
      if (!chartData || !chartData.labels || !chartData.datasets) {
        console.error("Invalid chart data structure:", chartData);
        this.showError("Invalid chart data structure");
        return;
      }

      const chartOptions = this.optionsValue || {};

      console.log("Processed chart data:", chartData);

      this.chart = new window.Chart(ctx, {
        type: this.typeValue,
        data: chartData,
        options: { ...defaultOptions, ...chartOptions },
      });

      console.log("Chart created successfully:", this.chart);
    } catch (error) {
      console.error("Error creating chart:", error);
      console.error("Data was:", this.dataValue);
      console.error("Type was:", this.typeValue);
      this.showError(`Chart error: ${error.message}`);
    }
  }

  showError(message) {
    this.canvasTarget.parentElement.innerHTML = `<p style="text-align: center; color: #dc3545; padding: 2rem; border: 1px solid #dc3545; border-radius: 4px; background: #f8d7da;">${message}</p>`;
  }

  updateChart(data) {
    if (this.chart) {
      this.chart.data = data;
      this.chart.update();
    }
  }
}
