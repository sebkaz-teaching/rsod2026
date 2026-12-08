/* One snapshot contains both the closed answers and the manually assessed code. */
(() => {
  'use strict';
  window.FinalExam = {
    mount(id, questions) {
      const root = document.getElementById(id);
      if (!root) return;
      const form = root.querySelector('form');
      const status = root.querySelector('[role="status"]');
      const submit = form.querySelector('[type="submit"]');
      const key = 'rsod-final-lab10-draft-v1';
      let previous = '';
      let requestId = '';
      let sending = false;
      const say = (message) => { status.textContent = message; };
      const shuffle = (items) => {
        const copy = items.slice();
        for (let i = copy.length - 1; i > 0; i--) {
          const random = new Uint32Array(1);
          crypto.getRandomValues(random);
          const j = random[0] % (i + 1);
          [copy[i], copy[j]] = [copy[j], copy[i]];
        }
        return copy;
      };
      const container = form.querySelector('[data-questions]');
      // Stable IDs preserve grading and drafts when question order changes.
      shuffle(questions).forEach((question, index) => {
        const fieldset = document.createElement('fieldset');
        const legend = document.createElement('legend');
        legend.textContent = `${index + 1}. ${question.prompt}`;
        fieldset.append(legend);
        shuffle(Object.entries(question.choices)).forEach(([value, text]) => {
          const label = document.createElement('label');
          label.className = 'exam-choice';
          const input = document.createElement('input');
          input.type = 'radio'; input.name = question.id; input.value = value; input.required = true;
          const span = document.createElement('span'); span.textContent = text;
          label.append(input, span); fieldset.append(label);
        });
        container.append(fieldset);
      });
      const snapshot = () => {
        const data = new FormData(form);
        const answers = {};
        questions.forEach((q) => { if (data.has(q.id)) answers[q.id] = data.get(q.id); });
        return {
          email: data.get('email').trim(), group: data.get('group'), answers,
          sql_code: data.get('sql_code').trim(), plpgsql_code: data.get('plpgsql_code').trim(),
          test_code: data.get('test_code').trim()
        };
      };
      const save = () => {
        try { sessionStorage.setItem(key, JSON.stringify({data: snapshot(), previous, requestId})); }
        catch (_) { /* Submission and download remain available without browser storage. */ }
      };
      try {
        const draft = JSON.parse(sessionStorage.getItem(key) || 'null');
        if (draft && draft.data) {
          ['email', 'group', 'sql_code', 'plpgsql_code', 'test_code'].forEach((field) => {
            if (typeof draft.data[field] === 'string') form.elements[field].value = draft.data[field];
          });
          questions.forEach((q) => {
            const value = draft.data.answers?.[q.id];
            if (['A', 'B', 'C', 'D'].includes(value)) form.elements[q.id].value = value;
          });
          previous = typeof draft.previous === 'string' ? draft.previous : '';
          requestId = typeof draft.requestId === 'string' ? draft.requestId : '';
          say('Przywrócono szkic z tej karty. Sprawdź dane przed wysłaniem.');
        }
      } catch (_) { /* Ignore an unreadable draft. */ }
      form.addEventListener('input', save);
      form.addEventListener('change', save);
      root.querySelector('[data-download]').addEventListener('click', () => {
        const data = snapshot();
        const text = `RSOD — test końcowy\nE-mail: ${data.email}\nGrupa: ${data.group}\n` +
          `Odpowiedzi: ${JSON.stringify(data.answers)}\n\n-- SQL\n${data.sql_code}\n\n` +
          `-- PL/pgSQL\n${data.plpgsql_code}\n\n-- Tests and explanation\n${data.test_code}\n`;
        const url = URL.createObjectURL(new Blob([text], {type: 'text/plain;charset=utf-8'}));
        const link = document.createElement('a'); link.href = url; link.download = 'rsod-test-koncowy.txt';
        document.body.append(link); link.click(); link.remove();
        setTimeout(() => URL.revokeObjectURL(url), 1000);
      });
      form.addEventListener('submit', async (event) => {
        event.preventDefault();
        if (sending || !form.reportValidity()) return;
        const data = snapshot();
        if (!/^[^\s@]+@(?:[a-z0-9-]+\.)*wat\.edu\.pl$/i.test(data.email)) {
          say('Podaj poprawny adres e-mail w domenie WAT.'); return;
        }
        if (Object.keys(data.answers).length !== questions.length ||
            ['sql_code', 'plpgsql_code', 'test_code'].some((field) => !data[field])) {
          say('Odpowiedz na wszystkie pytania i uzupełnij trzy pola pracy.'); return;
        }
        const serialized = JSON.stringify(data);
        if (serialized !== previous || !requestId) {
          requestId = crypto.randomUUID(); previous = serialized;
        }
        save();
        sending = true; submit.disabled = true;
        // Lock the submitted snapshot while the receipt is pending.
        const controls = Array.from(form.elements).filter((control) => !control.disabled);
        controls.forEach((control) => { control.disabled = true; });
        say('Zapisuję całą pracę…');
        const controller = new AbortController();
        const timer = setTimeout(() => controller.abort(), 15000);
        try {
          const response = await fetch(root.dataset.endpoint, {
            method: 'POST', credentials: 'omit', signal: controller.signal,
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({...data, request_id: requestId})
          });
          const receipt = await response.json();
          if (!response.ok || receipt.ok !== true) throw new Error('save_failed');
          const time = new Date(receipt.submitted_at).toLocaleString('pl-PL', {timeZone: 'Europe/Warsaw'});
          say(`Zapisano całą pracę #${receipt.id} (${time}). Pytania zamknięte: ` +
            `${receipt.closed_score}/${receipt.closed_max} pkt. SQL, PL/pgSQL i próby czekają na ręczną ocenę. ` +
            'To nie jest wynik końcowy ani potwierdzenie zaliczenia.');
          submit.textContent = 'Wyślij poprawioną wersję';
        } catch (_) {
          say('Nie otrzymano potwierdzenia zapisu. Zachowano wpisaną pracę. ' +
            'Pobierz kopię i spróbuj ponownie; ta sama praca nie utworzy duplikatu.');
        } finally {
          clearTimeout(timer); controls.forEach((control) => { control.disabled = false; });
          submit.disabled = false; sending = false;
        }
      });
    }
  };
})();
