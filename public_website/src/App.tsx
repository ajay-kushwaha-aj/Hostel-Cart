import React from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';

const Layout: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <>
    <header>
      <div className="container">
        <nav aria-label="Primary navigation">
          <Link to="/" className="brand">HostelCart</Link>
          <div className="nav-links">
            <Link to="/about">About</Link>
            <Link to="/how-it-works">How It Works</Link>
            <Link to="/download">Download</Link>
            <Link to="/faq">FAQ</Link>
            <Link to="/contact">Contact</Link>
          </div>
        </nav>
      </div>
    </header>
    <main className="container">{children}</main>
    <footer>
      <div className="container">
        <div className="footer-links">
          <Link to="/privacy-policy">Privacy Policy</Link>
          <Link to="/terms">Terms & Conditions</Link>
          <Link to="/refunds">Cancellation & Refund Info</Link>
          <Link to="/delete-account">Account Deletion</Link>
        </div>
        <p>
          HostelCart is a collaborative cart coordination tool. It does not place orders automatically,
          hold funds, or represent Zepto, Blinkit, Swiggy Instamart, Flipkart Minutes, or Amazon.
        </p>
      </div>
    </footer>
  </>
);

const HomePage = () => (
  <div className="card">
    <span className="badge">Android-First Collaborative Shopping</span>
    <h1 style={{ marginTop: 12 }}>Shop Together. Save Together. No Unnecessary Items.</h1>
    <p className="muted">
      Combine everyday essentials with hostel mates to hit your planning Target without buying extra
      items you do not need. Protected by Private Cart Mode.
    </p>
    <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', marginTop: 20 }}>
      <Link className="btn" to="/download">Download Android App</Link>
      <Link className="btn-outline" to="/how-it-works">How It Works</Link>
    </div>
  </div>
);

const JoinFallbackPage = () => {
  const { token } = useParams();
  return (
    <div className="card">
      <h1>Join Group on HostelCart</h1>
      <p className="muted">
        To protect member privacy, this web fallback never displays cart items or participant details.
        Open the HostelCart Android app after signing in to join this group.
      </p>
      <p>
        <strong>Invite reference:</strong> <code>{token ? `${token.slice(0, 4)}••••` : 'Invalid'}</code>
      </p>
      <Link className="btn" to="/download">Get HostelCart for Android</Link>
    </div>
  );
};

export const App: React.FC = () => (
  <Layout>
    <Routes>
      <Route path="/" element={<HomePage />} />
      <Route
        path="/about"
        element={
          <div className="card">
            <h1>About HostelCart</h1>
            <p className="muted">
              Built for university students, hostel residents, and PG communities to coordinate small
              quick-commerce orders together transparently.
            </p>
          </div>
        }
      />
      <Route
        path="/how-it-works"
        element={
          <div className="card">
            <h1>How It Works</h1>
            <ol className="muted">
              <li>Create a Group and set a planning Target for your preferred retailer.</li>
              <li>Share an invite link or code with trusted hostel mates.</li>
              <li>Add only what you need — enable Private Cart Mode to keep products hidden.</li>
              <li>Lock the Group, split eligible charges fairly, and check out manually in the retailer app.</li>
            </ol>
          </div>
        }
      />
      <Route
        path="/download"
        element={
          <div className="card">
            <h1>Download HostelCart</h1>
            <p className="muted">
              Android app distribution link will be published here once Play Store closed/production
              testing is live.
            </p>
          </div>
        }
      />
      <Route
        path="/faq"
        element={
          <div className="card">
            <h1>Frequently Asked Questions</h1>
            <h2>Does HostelCart hold or collect money?</h2>
            <p className="muted">No. All payments are settled directly between participants outside the app.</p>
            <h2>Who can see my items in Private Cart Mode?</h2>
            <p className="muted">Only you — and the Checkout Coordinator if you grant explicit consent for that order.</p>
          </div>
        }
      />
      <Route
        path="/contact"
        element={
          <div className="card">
            <h1>Contact & Support</h1>
            <p className="muted">Configure your business-controlled domain emails before launch:</p>
            <ul className="muted">
              <li>General support: <code>support@YOURDOMAIN</code></li>
              <li>Privacy inquiries: <code>privacy@YOURDOMAIN</code></li>
              <li>Grievance officer: <code>grievance@YOURDOMAIN</code></li>
            </ul>
          </div>
        }
      />
      <Route
        path="/privacy-policy"
        element={
          <div className="card">
            <h1>Privacy Policy (Draft Placeholder)</h1>
            <p className="muted">
              Must be completed and reviewed by India-qualified legal counsel against DPDP Act and
              Google Play requirements before public launch.
            </p>
          </div>
        }
      />
      <Route
        path="/terms"
        element={
          <div className="card">
            <h1>Terms & Conditions (Draft Placeholder)</h1>
            <p className="muted">
              HostelCart is a coordination tool only. Final prices, availability, and delivery terms
              are determined by the third-party retailer app. Legal review required before launch.
            </p>
          </div>
        }
      />
      <Route
        path="/refunds"
        element={
          <div className="card">
            <h1>Cancellation & Refund Information</h1>
            <p className="muted">
              HostelCart does not collect or hold order funds in the MVP. Orders are paid for in the
              retailer’s own app, and the retailer’s refund/cancellation policy governs that transaction.
            </p>
          </div>
        }
      />
      <Route
        path="/delete-account"
        element={
          <div className="card">
            <h1>Account Deletion Request</h1>
            <p className="muted">
              You can request account deletion inside the HostelCart Android app (Profile → Account
              Deletion Request). If you have uninstalled the app, email <code>privacy@YOURDOMAIN</code>{' '}
              from your registered email address.
            </p>
          </div>
        }
      />
      <Route path="/join/:token" element={<JoinFallbackPage />} />
      <Route
        path="*"
        element={
          <div className="card">
            <h1>Page Not Found</h1>
            <p className="muted">The page you requested does not exist.</p>
            <Link className="btn" to="/">Back to Home</Link>
          </div>
        }
      />
    </Routes>
  </Layout>
);
