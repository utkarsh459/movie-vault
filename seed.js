const mongoose = require('mongoose');
require('dotenv').config();

const Movie = require('./models/Movie');

const movies = [];

for (let i = 1; i <= 50; i++) {
  movies.push({
    title: `Movie ${i}`,
    description: `Description for Movie ${i}`,
    tmdbId: 100000 + i,
    posterPath: `/poster${i}.jpg`,
    imdbUrl: `https://www.imdb.com/title/tt${1000000 + i}/`,
    genres: ['Action'],
    rating: Math.floor(Math.random() * 10) + 1,
    status: 'havent_watched',
    collections: [],
  });
}

async function seedMovies() {
  try {
    await mongoose.connect(process.env.MONGO_URI);

    await Movie.deleteMany({});
    await Movie.insertMany(movies);

    console.log(`Inserted ${movies.length} movies`);

    process.exit();
  } catch (error) {
    console.error(error);
    process.exit(1);
  }
}

seedMovies();