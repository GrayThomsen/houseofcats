import {Component} from "react";

export default class ErrorBoundary extends Component {
  state = {hasError: false};

  static getDerivedStateFromError() {
    return {hasError: true};
  }

  componentDidCatch(error, errorInfo) {
    console.error("Siden kunne ikke vises:", error, errorInfo);
  }

  render() {
    if (this.state.hasError) {
      return (
        <section
          role="alert"
          className="mx-auto max-w-xl rounded-2xl border border-[var(--rosa)] bg-[var(--offwhite)] p-6 text-center"
        >
          <h1>Siden kunne ikke vises</h1>
          <p className="mt-2 text-[var(--slate)]">
            Der opstod en uventet fejl. Genindlæs siden, eller forsøg igen
            senere.
          </p>
          <button
            type="button"
            className="mt-4 rounded-lg border border-black bg-black px-4 py-2 text-white"
            onClick={() => window.location.reload()}
          >
            Genindlæs siden
          </button>
        </section>
      );
    }

    return this.props.children;
  }
}
