// Set NEXT_PUBLIC_FORM_URL to the Google Form link.
const FORM_URL = process.env.NEXT_PUBLIC_FORM_URL || '#';

// Native popover API: no JS needed. Esc or a click outside closes it.
function More({ id, title, children }) {
  return (
    <>
      <button className="more" popoverTarget={id}>Read more</button>
      <div id={id} popover="auto" className="pop">
        <h2>{title}</h2>
        {children}
        <button className="close" popoverTarget={id} popoverTargetAction="hide">Close</button>
      </div>
    </>
  );
}

export default function Home() {
  return (
    <main>
      <header>
        <img src="/skimmer_mark.svg" alt="Skimmer Buddy logo" width="52" />
        <div>
          <h1>Skimmer Buddy</h1>
          <p className="tag">Save any line with one hotkey. Find it a month later, even if you forgot the exact words.</p>
        </div>
        <a className="btn" href={FORM_URL}>Tell me what you think</a>
      </header>

      <div className="body">
        <div className="cards">
          <section className="card">
            <h2>Why I built it</h2>
            <p>I read a lot. But when I sit down to write, I can&rsquo;t remember the fact or quote I need. I want to be a writer who backs every point with one.</p>
        <More id="why" title="Why I built it">
          <p>I read a lot. Articles, books, threads. Along the way I save the good facts and quotes.</p>
          <p>Then I sit down to write an article or reply to someone online, and it is all gone. I know I read something perfect for this, but I can&rsquo;t remember the words, and searching my notes for the wrong words finds nothing.</p>
          <p>I want to be a writer who backs every point with a real fact or quote, at the moment I need it. So I built Skimmer Buddy: save in one keystroke, and find it later by what it means, not the words you happen to remember.</p>
        </More>

          </section>

          <section className="card">
            <h2>How it works</h2>
        <ul>
          <li>Select text in any app, press <kbd>⌃ ⌥ S</kbd> (Windows: <kbd>Ctrl Alt S</kbd>). Saved, and sorted into a category.</li>
          <li>Press <kbd>⌃ ⌥ F</kbd> (Windows: <kbd>Ctrl Alt F</kbd>) to search by keyword or by idea.</li>
        </ul>
        <More id="how" title="How it works">
          <ul>
            <li>Each quote is saved with its source and date, under one of 10 starter categories: AI, Programming, Software Design, Best Practices, Product, Leadership, Business, Philosophy, Productivity, Writing.</li>
            <li>Search by exact keyword, optionally inside one category. Or describe the idea and it finds quotes with a similar meaning.</li>
            <li><kbd>⌃ ⌥ L</kbd> (Windows: <kbd>Ctrl Alt L</kbd>) opens your library to browse, copy and export to CSV.</li>
            <li>Nothing leaves your machine. I chose that on purpose: your reading is yours.</li>
          </ul>
        </More>

          </section>

          <section className="card">
            <h2>Who it&rsquo;s for</h2>
            <p>Writers, builders and curious readers.</p>
            <More id="uses" title="Who it&rsquo;s for">
              <p>Anyone who collects ideas as they read and wants them back when they write.</p>
              <ul>
                <li><b>Writers:</b> pull the right fact or quote into an article.</li>
                <li><b>Social posters:</b> reply with something sharp and sourced.</li>
                <li><b>Professionals:</b> keep lines from docs, talks and books by topic.</li>
              </ul>
            </More>
          </section>

          <section className="card">
            <h2>What&rsquo;s next</h2>
            <p>Sync, mobile, voice, manual entry.</p>
            <More id="future" title="What&rsquo;s next">
              <p>This is v1, kept small on purpose. What comes next depends on what you tell me.</p>
              <ul>
                <li>Sync across your devices</li>
                <li>Mobile device</li>
                <li>Voice input</li>
                <li>Manual entry</li>
              </ul>
            </More>
          </section>
        </div>

        <div className="side">
          <img className="demo" src="/demo.gif" alt="Skimmer Buddy search results" />
          <a className="star" href="https://github.com/priyanshus/skimmer_buddy">
            <span className="starIcon">★</span>
            <span>
              <b>Star Skimmer Buddy on GitHub</b>
              <small>Like it? A star helps others find it.</small>
            </span>
          </a>
        </div>
      </div>
    </main>
  );
}
